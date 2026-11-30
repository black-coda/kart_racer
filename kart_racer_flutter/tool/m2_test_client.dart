// M2 spike test client (APP.md M2, task 4 and 5).
//
// Simulates players over real WebSockets: every player opens the
// streaming `joinRace` call through the generated client, sends inputs
// at 30 Hz, and measures round-trip time and snapshot arrival
// intervals. Start the development server first:
//
//   cd kart_racer_server && serverpod runner start
//   cd kart_racer_flutter && dart run tool/m2_test_client.dart \
//       [--host URL] [--players N] [--delay-ms N]
//
// --delay-ms starts a local TCP proxy that delays every byte in both
// directions (real wire-level latency, no root, no machine-wide
// network changes). The delay is fixed, so it adds latency but no
// jitter.

// This is a measurement script: printing to stdout is the output.
// ignore_for_file: avoid_print

import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:kart_racer_client/kart_racer_client.dart';

/// Must match `RaceEndpoint.currentProtocolVersion` on the server.
const _protocolVersion = 1;

/// Input rate: one input per server tick, 30 Hz (APP.md section 4).
const _inputInterval = Duration(microseconds: 33333);

const _runDuration = Duration(seconds: 10);

/// How long to wait for the server to end the call after the inputs
/// close. One tick is 33 ms, so 2 s is generous.
const _closeTimeout = Duration(seconds: 2);

Future<void> main(List<String> args) async {
  var host = 'http://localhost:8080';
  var playerCount = 2;
  var delayMs = 0;
  for (var i = 0; i < args.length; i++) {
    String requireValue() {
      if (i + 1 >= args.length) {
        throw ArgumentError('missing value for ${args[i]}');
      }
      return args[++i];
    }

    switch (args[i]) {
      case '--host':
        host = requireValue();
      case '--players':
        playerCount = int.parse(requireValue());
      case '--delay-ms':
        delayMs = int.parse(requireValue());
      default:
        throw ArgumentError(
          'unknown argument ${args[i]}; use --host, --players or --delay-ms',
        );
    }
  }

  ServerSocket? proxy;
  if (delayMs > 0) {
    final target = Uri.parse(host);
    proxy = await _startDelayProxy(delayMs, target.port);
    host = 'http://127.0.0.1:${proxy.port}';
    print(
      'bad network: every byte delayed $delayMs ms '
      '(proxy on port ${proxy.port} -> ${target.host}:${target.port})',
    );
  }

  print(
    'M2 spike: $playerCount players, ${_runDuration.inSeconds} s at 30 Hz, $host',
  );

  final players = [
    for (var i = 0; i < playerCount; i++) _SpikePlayer(host, 'player$i'),
  ];
  final results = await Future.wait(
    players.map((player) async {
      try {
        return await player.run();
      } on RoomFull catch (error) {
        // The room cap (RaceRoom.maxPlayers): refused players are a
        // normal outcome, not a crash.
        print(
          '${player.playerId}: refused — ${error.message} '
          '(max ${error.maxPlayers} players)',
        );
        return null;
      }
    }),
  );

  for (final result in results) {
    if (result != null) _printReport(result);
  }
  print(
    'Note: RTT is input-to-ack time. It includes up to one tick of server '
    'tick alignment per side, so it is an upper bound on network latency.',
  );
  await proxy?.close();
  exit(0);
}

/// Starts a local TCP proxy that forwards every byte to the API
/// server on [targetPort] after a fixed [delayMs]. This delays the
/// WebSocket handshake and every frame in both directions: real
/// wire-level latency, contained in this process. The delay is the
/// same for every chunk, so chunk order (and TCP order) is preserved.
Future<ServerSocket> _startDelayProxy(int delayMs, int targetPort) async {
  final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
  server.listen((client) async {
    final Socket target;
    try {
      target = await Socket.connect(InternetAddress.loopbackIPv4, targetPort);
    } catch (_) {
      client.destroy();
      return;
    }
    // Each pipe only ever writes to (and destroys) its own
    // destination socket, so one flag guards both. `Socket` has no
    // `destroyed` getter, so we track it here.
    void pipe(Socket from, Socket to) {
      var closed = false;
      void close() {
        if (closed) return;
        closed = true;
        to.destroy();
      }

      from.listen(
        (data) {
          Future<void>.delayed(Duration(milliseconds: delayMs), () {
            if (!closed) to.add(data);
          });
        },
        onDone: () {
          // Delay the close too, so pending data is not cut off.
          Future<void>.delayed(Duration(milliseconds: delayMs), close);
        },
        onError: (_) => close(),
        cancelOnError: true,
      );
    }

    pipe(client, target);
    pipe(target, client);
  });
  return server;
}

/// One simulated player: its own [Client] (its own WebSocket), inputs
/// at 30 Hz, measurements from the incoming snapshots.
class _SpikePlayer {
  _SpikePlayer(this.host, this.playerId);

  final String host;
  final String playerId;

  Future<_SpikeResult> run() async {
    final client = Client(host);
    final inputs = StreamController<PlayerInput>();

    // Send time of every unacknowledged input, keyed by sequence.
    final sentAt = <int, DateTime>{};
    final rtts = <double>[];
    final intervals = <double>[];
    var inputsSent = 0;
    var snapshotsReceived = 0;
    var snapshotsWithAllPlayers = 0;
    var missedTicks = 0;

    final ended = Completer<void>();
    Object? streamError;

    final snapshots = client.race.joinRace(
      _protocolVersion,
      playerId,
      inputs.stream,
    );
    DateTime? lastArrival;
    int? lastTick;
    final subscription = snapshots.listen(
      (snapshot) {
        final now = DateTime.now();
        snapshotsReceived++;
        if (lastArrival != null) {
          intervals.add(now.difference(lastArrival!).inMicroseconds / 1000.0);
          if (snapshot.serverTick > lastTick! + 1) {
            missedTicks += snapshot.serverTick - lastTick! - 1;
          }
        }
        lastArrival = now;
        lastTick = snapshot.serverTick;
        if (snapshot.players.length > 1) {
          snapshotsWithAllPlayers++;
        }

        for (final player in snapshot.players) {
          if (player.playerId != playerId) continue;
          final acknowledged = player.lastProcessedInputSequence;
          sentAt.removeWhere((sequence, sent) {
            if (sequence > acknowledged) return false;
            if (sequence == acknowledged) {
              rtts.add(now.difference(sent).inMicroseconds / 1000.0);
            }
            return true;
          });
        }
      },
      onError: (Object error) {
        streamError ??= error;
        if (!ended.isCompleted) ended.complete();
      },
      onDone: () {
        if (!ended.isCompleted) ended.complete();
      },
    );

    var sequence = 0;
    final sender = Timer.periodic(_inputInterval, (_) {
      sentAt[sequence] = DateTime.now();
      inputs.add(
        PlayerInput(
          sequence: sequence,
          tick: sequence,
          throttle: 1,
          steering: 0,
          brake: 0,
          drift: false,
        ),
      );
      sequence++;
      inputsSent++;
    });

    await Future<void>.delayed(_runDuration);
    sender.cancel();

    // Stop sending: the server ends the call when the input stream
    // closes. A controller that was never listened to never finishes
    // close(), so guard on hasListener.
    if (inputs.hasListener) {
      await inputs.close();
    } else {
      unawaited(inputs.close());
    }
    try {
      await ended.future.timeout(_closeTimeout);
    } on TimeoutException {
      print('$playerId: server did not end the call after inputs closed');
    }
    await subscription.cancel();
    await client.closeStreamingMethodConnections();

    if (streamError != null) {
      throw streamError!;
    }

    return _SpikeResult(
      playerId: playerId,
      inputsSent: inputsSent,
      snapshotsReceived: snapshotsReceived,
      snapshotsWithAllPlayers: snapshotsWithAllPlayers,
      missedTicks: missedTicks,
      rtts: rtts,
      intervals: intervals,
    );
  }
}

class _SpikeResult {
  _SpikeResult({
    required this.playerId,
    required this.inputsSent,
    required this.snapshotsReceived,
    required this.snapshotsWithAllPlayers,
    required this.missedTicks,
    required this.rtts,
    required this.intervals,
  });

  final String playerId;
  final int inputsSent;
  final int snapshotsReceived;
  final int snapshotsWithAllPlayers;
  final int missedTicks;
  final List<double> rtts;
  final List<double> intervals;
}

void _printReport(_SpikeResult result) {
  print(
    '${result.playerId}: sent ${result.inputsSent} inputs, received '
    '${result.snapshotsReceived} snapshots '
    '(${result.snapshotsWithAllPlayers} with all players), '
    'missed ticks ${result.missedTicks}',
  );
  print('  RTT ms:            ${_stats(result.rtts)}');
  print('  snapshot interval: ${_stats(result.intervals)}');
}

String _stats(List<double> values) {
  if (values.isEmpty) return 'no samples';
  final sorted = [...values]..sort();
  final mean = values.reduce((a, b) => a + b) / values.length;
  final variance =
      values
          .map((value) => (value - mean) * (value - mean))
          .reduce(
            (a, b) => a + b,
          ) /
      values.length;
  return 'min ${sorted.first.toStringAsFixed(1)} / '
      'avg ${mean.toStringAsFixed(1)} / '
      'max ${sorted.last.toStringAsFixed(1)} / '
      'stddev ${sqrt(variance).toStringAsFixed(1)} '
      '(n=${values.length})';
}
