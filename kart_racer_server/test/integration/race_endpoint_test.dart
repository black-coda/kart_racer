import 'dart:async';

import 'package:kart_racer_server/src/generated/protocol.dart';
import 'package:kart_racer_server/src/race/race_room.dart';
import 'package:test/test.dart';

// Import the generated test helper file, it contains everything you need.
import 'test_tools/serverpod_test_tools.dart';

PlayerInput _input(int sequence, {double throttle = 0, double steering = 0}) =>
    PlayerInput(
      sequence: sequence,
      tick: 0,
      throttle: throttle,
      steering: steering,
      brake: 0,
      drift: false,
    );

void main() {
  // The room is shared by all calls in this server instance, so every
  // assertion filters snapshots by player id instead of assuming the
  // room only holds the players of the current test.
  withServerpod('Given Race endpoint', (sessionBuilder, endpoints) {
    late StreamController<PlayerInput> aliceInput;
    late StreamController<PlayerInput> bobInput;

    setUp(() {
      aliceInput = StreamController<PlayerInput>();
      bobInput = StreamController<PlayerInput>();
    });

    tearDown(() async {
      // A StreamController that was never listened to never finishes
      // close(), so only await the ones a stream method listened to.
      for (final controller in [aliceInput, bobInput]) {
        if (controller.hasListener) {
          await controller.close();
        } else {
          unawaited(controller.close());
        }
      }
    });

    test(
      'when joining with an unknown protocol version then a typed ProtocolMismatch ends the call',
      () async {
        final snapshots = endpoints.race.joinRace(
          sessionBuilder,
          99,
          'eve',
          aliceInput.stream,
        );

        await expectLater(snapshots, emitsError(isA<ProtocolMismatch>()));
      },
    );

    test(
      'when two players join then both receive snapshots with both players and acknowledged inputs',
      () async {
        final aliceSnapshots = endpoints.race.joinRace(
          sessionBuilder,
          1,
          'alice',
          aliceInput.stream,
        );
        final bobSnapshots = endpoints.race.joinRace(
          sessionBuilder,
          1,
          'bob',
          bobInput.stream,
        );

        final aliceSeen = <RaceSnapshot>[];
        final bobSeen = <RaceSnapshot>[];
        final aliceDone = Completer<void>();
        final bobDone = Completer<void>();
        aliceSnapshots.listen(aliceSeen.add, onDone: aliceDone.complete);
        bobSnapshots.listen(bobSeen.add, onDone: bobDone.complete);

        aliceInput.add(_input(7, throttle: 1));
        await Future<void>.delayed(const Duration(milliseconds: 250));

        // Alice's input reached the room: her snapshot acknowledges
        // sequence 7 and her fake car moved forward.
        bool acknowledged(RaceSnapshot snapshot) => snapshot.players.any(
          (player) =>
              player.playerId == 'alice' &&
              player.lastProcessedInputSequence == 7 &&
              player.position.z > 0,
        );
        expect(
          aliceSeen.any(acknowledged),
          isTrue,
          reason: 'alice must see her own input applied',
        );
        expect(
          bobSeen.any(acknowledged),
          isTrue,
          reason: 'bob must see alice move',
        );

        // Both clients subscribe to the same room: every snapshot
        // lists both players, in join order.
        expect(
          aliceSeen.last.players.map((player) => player.playerId),
          ['alice', 'bob'],
        );
        expect(
          bobSeen.last.players.map((player) => player.playerId),
          ['alice', 'bob'],
        );

        // The tick counter advances for both clients.
        expect(
          aliceSeen.last.serverTick,
          greaterThan(aliceSeen.first.serverTick),
        );
        expect(bobSeen.last.serverTick, greaterThan(bobSeen.first.serverTick));

        // Closing the input streams ends both calls cleanly.
        await aliceInput.close();
        await bobInput.close();
        await aliceDone.future.timeout(const Duration(seconds: 2));
        await bobDone.future.timeout(const Duration(seconds: 2));
      },
    );

    test(
      'when the room holds maxPlayers then a fifth join ends with a typed RoomFull',
      () async {
        final seats = [
          for (var i = 0; i < RaceRoom.maxPlayers; i++)
            StreamController<PlayerInput>(),
        ];
        final seatDone = [
          for (var i = 0; i < RaceRoom.maxPlayers; i++) Completer<void>(),
        ];
        final seat0Seen = <RaceSnapshot>[];
        final lateInput = StreamController<PlayerInput>();

        try {
          for (var i = 0; i < seats.length; i++) {
            final snapshots = endpoints.race.joinRace(
              sessionBuilder,
              1,
              'seat$i',
              seats[i].stream,
            );
            snapshots.listen(
              i == 0 ? seat0Seen.add : (_) {},
              onDone: seatDone[i].complete,
            );
          }

          // Wait until the room reports every seat taken.
          await Future.doWhile(() async {
            await Future<void>.delayed(const Duration(milliseconds: 20));
            return !seat0Seen.any(
              (snapshot) => snapshot.players.length == RaceRoom.maxPlayers,
            );
          }).timeout(const Duration(seconds: 2));

          // The fifth join is refused with a typed error, over the stream.
          final late = endpoints.race.joinRace(
            sessionBuilder,
            1,
            'late',
            lateInput.stream,
          );
          await expectLater(late, emitsError(isA<RoomFull>()));

          // The refused player never entered the room.
          expect(
            seat0Seen.last.players.map((player) => player.playerId),
            isNot(contains('late')),
          );
          expect(seat0Seen.last.players, hasLength(RaceRoom.maxPlayers));
        } finally {
          for (final controller in [...seats, lateInput]) {
            if (controller.hasListener) {
              await controller.close();
            } else {
              unawaited(controller.close());
            }
          }
          for (final done in seatDone) {
            await done.future.timeout(const Duration(seconds: 2));
          }
        }
      },
    );
  });
}
