import 'dart:async';

import '../generated/protocol.dart';

/// One connected player and that player's fake simulation state.
///
/// The fake state exists only to make snapshots change (APP.md M2 task
/// 3): the spike measures networking, not physics. The real step
/// function from kart_racer_core does not run in this milestone.
class _RoomPlayer {
  _RoomPlayer(this.playerId);

  final String playerId;
  PlayerInput? latestInput;
  double x = 0;
  double z = 0;
}

/// A server-side race room: a list of players plus the 30 Hz tick loop.
///
/// [tickInterval] matches the 30 ticks per second in APP.md section 4.
/// The timer and every method run on the server's event loop, so the
/// player list needs no locking. Hard rule 5 (no real time) applies to
/// kart_racer_core only; the server owns real time by design.
class RaceRoom {
  RaceRoom({required this.roomId});

  /// Identifier of this room, reserved for multi-room support in M4.
  final String roomId;

  /// One tick is 1/30 second, in microseconds, to stay near 30 Hz.
  static const tickInterval = Duration(microseconds: 33333);
  static const _tickSeconds = 1 / 30;

  /// Player limit per room. Developer decision (2026-11-30): 4 players.
  /// The M2 spike measured 8 players as a safety margin; 4 is the
  /// design target.
  static const maxPlayers = 4;

  /// Fake speeds: full throttle moves +Z, full steering moves +X.
  static const _forwardSpeed = 10.0;
  static const _strafeSpeed = 5.0;

  final List<_RoomPlayer> _players = [];
  final StreamController<RaceSnapshot> _snapshots =
      StreamController<RaceSnapshot>.broadcast();

  Timer? _timer;

  /// Current server tick, counted from [start].
  int tick = 0;

  /// Snapshots for the current tick, emitted to all subscribers.
  Stream<RaceSnapshot> get snapshots => _snapshots.stream;

  /// Players in join order.
  int get playerCount => _players.length;

  /// Adds a player in join order. Re-adding the same id does nothing
  /// and returns true. Returns false when the id is new and the room
  /// already holds [maxPlayers] players.
  bool addPlayer(String playerId) {
    if (_players.any((player) => player.playerId == playerId)) {
      return true;
    }
    if (_players.length >= maxPlayers) {
      return false;
    }
    _players.add(_RoomPlayer(playerId));
    return true;
  }

  /// Removes a player. Unknown ids are ignored.
  void removePlayer(String playerId) {
    _players.removeWhere((player) => player.playerId == playerId);
  }

  /// Records the player's latest input; inputs from unknown players
  /// are ignored.
  void applyInput(String playerId, PlayerInput input) {
    for (final player in _players) {
      if (player.playerId == playerId) {
        player.latestInput = input;
        return;
      }
    }
  }

  /// Starts the 30 Hz loop. Calling it twice does nothing.
  void start() {
    if (_timer != null) {
      return;
    }
    _timer = Timer.periodic(tickInterval, (_) => _onTick());
  }

  /// Stops the 30 Hz loop without tearing the room down.
  void stop() {
    _timer?.cancel();
    _timer = null;
  }

  /// Stops the loop and closes the snapshot stream. Subscribers finish.
  void dispose() {
    stop();
    _snapshots.close();
  }

  void _onTick() {
    tick++;
    _snapshots.add(
      RaceSnapshot(serverTick: tick, players: _advanceFakePlayers()),
    );
  }

  /// The fake simulation: integrate each player's latest input by one
  /// tick. Placeholder values fill the fields the fake model does not
  /// compute.
  List<PlayerSnapshot> _advanceFakePlayers() {
    final snapshots = <PlayerSnapshot>[];
    for (final player in _players) {
      final input = player.latestInput;
      final throttle = input?.throttle ?? 0.0;
      final steering = input?.steering ?? 0.0;
      player.x += steering * _strafeSpeed * _tickSeconds;
      player.z += throttle * _forwardSpeed * _tickSeconds;
      snapshots.add(
        PlayerSnapshot(
          playerId: player.playerId,
          lastProcessedInputSequence: input?.sequence ?? 0,
          position: Vec3(x: player.x, y: 0, z: player.z),
          heading: 0,
          velocity: Vec3(
            x: steering * _strafeSpeed,
            y: 0,
            z: throttle * _forwardSpeed,
          ),
          lap: 0,
          nextCheckpoint: 0,
        ),
      );
    }
    return snapshots;
  }
}
