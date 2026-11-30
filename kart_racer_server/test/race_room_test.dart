import 'package:kart_racer_server/src/generated/protocol.dart';
import 'package:kart_racer_server/src/race/race_room.dart';
import 'package:test/test.dart';

void main() {
  test('players are held in join order and unknown ids are ignored', () {
    final room = RaceRoom(roomId: 'r1');
    room.addPlayer('alice');
    room.addPlayer('bob');
    room.addPlayer('alice'); // duplicate: no change
    expect(room.playerCount, 2);

    room.applyInput(
      'mallory',
      PlayerInput(
        sequence: 1,
        tick: 0,
        throttle: 1,
        steering: 0,
        brake: 0,
        drift: false,
      ),
    );
    expect(room.playerCount, 2);

    room.removePlayer('alice');
    expect(room.playerCount, 1);
    room.dispose();
  });

  test(
    'the 30 Hz loop emits snapshots that acknowledge inputs and move',
    () async {
      final room = RaceRoom(roomId: 'r2');
      room.addPlayer('alice');
      room.applyInput(
        'alice',
        PlayerInput(
          sequence: 42,
          tick: 1,
          throttle: 1,
          steering: 1,
          brake: 0,
          drift: false,
        ),
      );

      final received = <RaceSnapshot>[];
      room.snapshots.listen(received.add);
      room.start();
      await Future<void>.delayed(const Duration(milliseconds: 350));
      room.stop();

      expect(received, isNotEmpty);
      final last = received.last;
      expect(last.serverTick, greaterThanOrEqualTo(received.length));
      final alice = last.players.single;
      expect(alice.playerId, 'alice');
      expect(alice.lastProcessedInputSequence, 42);
      expect(alice.position.z, greaterThan(0));
      expect(alice.position.x, greaterThan(0));
      room.dispose();
    },
  );

  test('the loop runs at about 30 ticks per second', () async {
    final room = RaceRoom(roomId: 'r3');
    room.start();
    await Future<void>.delayed(const Duration(milliseconds: 350));
    room.stop();
    // Expect about 10.5 ticks in 350 ms; the bounds are wide so a busy
    // CI machine does not fail a correct loop.
    expect(room.tick, inInclusiveRange(5, 20));
    room.dispose();
  });

  test('stop halts the loop and dispose closes the stream', () async {
    final room = RaceRoom(roomId: 'r4')..start();
    await Future<void>.delayed(const Duration(milliseconds: 100));
    room.stop();
    final frozen = room.tick;
    expect(frozen, greaterThan(0));

    await Future<void>.delayed(const Duration(milliseconds: 150));
    expect(room.tick, frozen);

    var completed = false;
    room.snapshots.listen(null, onDone: () => completed = true);
    room.dispose();
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(completed, isTrue);
  });

  test('new players are refused once the room holds maxPlayers', () {
    final room = RaceRoom(roomId: 'r5');
    for (var i = 0; i < RaceRoom.maxPlayers; i++) {
      expect(room.addPlayer('p$i'), isTrue, reason: 'seat $i accepted');
    }
    expect(room.playerCount, RaceRoom.maxPlayers);

    // A fifth new id is refused and changes nothing.
    expect(room.addPlayer('p4'), isFalse);
    expect(room.playerCount, RaceRoom.maxPlayers);

    // Re-adding an existing id is still allowed when full.
    expect(room.addPlayer('p0'), isTrue);
    expect(room.playerCount, RaceRoom.maxPlayers);
    room.dispose();
  });
}
