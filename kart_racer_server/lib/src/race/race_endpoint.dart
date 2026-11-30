import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'race_room.dart';

/// Streaming entry point for the M2 network spike: one shared room.
///
/// A client calls [joinRace] with the protocol version it speaks, a
/// player id, and a stream of its inputs; the server answers with the
/// room's snapshot stream over the same call. The real game replaces
/// the fake simulation inside [RaceRoom] in a later milestone.
class RaceEndpoint extends Endpoint {
  /// Protocol version this server speaks. A client that sends another
  /// value is refused with [ProtocolMismatch] before it reaches the room.
  static const currentProtocolVersion = 1;

  /// The spike runs exactly one room. Multi-room selection is M4.
  RaceRoom? _room;

  /// Joins the shared room.
  ///
  /// Throws [ProtocolMismatch] as a typed stream error when
  /// [protocolVersion] is not [currentProtocolVersion]. The call ends
  /// when the client cancels, when [input] closes, or when the room
  /// closes; all three paths remove the player from the room.
  Stream<RaceSnapshot> joinRace(
    Session session,
    int protocolVersion,
    String playerId,
    Stream<PlayerInput> input,
  ) async* {
    if (protocolVersion != currentProtocolVersion) {
      session.log(
        'refused player $playerId: protocol $protocolVersion, '
        'server speaks $currentProtocolVersion',
        level: LogLevel.warning,
      );
      throw ProtocolMismatch(
        message: 'server speaks protocol $currentProtocolVersion',
        serverProtocolVersion: currentProtocolVersion,
      );
    }

    final room = _sharedRoom();
    if (!room.addPlayer(playerId)) {
      // Thrown before the player is added and before the input stream
      // is listened to, so no cleanup is needed — same shape as the
      // ProtocolMismatch refusal above.
      session.log(
        'refused player $playerId: room ${room.roomId} is full '
        '(${RaceRoom.maxPlayers} players)',
        level: LogLevel.warning,
      );
      throw RoomFull(
        message: 'room ${room.roomId} is full',
        maxPlayers: RaceRoom.maxPlayers,
      );
    }
    session.log('player $playerId joined room ${room.roomId}');

    // The input stream closing (or failing) ends the whole call: a
    // player that stops sending inputs is gone. The check runs after
    // each yielded snapshot, so teardown is at most one tick late.
    var inputClosed = false;
    final inputSubscription = input.listen(
      (playerInput) => room.applyInput(playerId, playerInput),
      onError: (Object error) {
        session.log(
          'input stream for $playerId failed: $error',
          level: LogLevel.warning,
        );
        inputClosed = true;
      },
      onDone: () => inputClosed = true,
    );

    try {
      await for (final snapshot in room.snapshots) {
        yield snapshot;
        if (inputClosed) {
          break;
        }
      }
    } finally {
      // Runs on every exit: client cancel, input closed, room closed.
      // Endpoint has no shutdown hook in Serverpod 4.1.2, so the room
      // itself lives until the server process exits.
      await inputSubscription.cancel();
      room.removePlayer(playerId);
      session.log('player $playerId left room ${room.roomId}');
    }
  }

  /// Returns the one shared room, creating and starting it on first use.
  RaceRoom _sharedRoom() {
    return _room ??= RaceRoom(roomId: 'spike')..start();
  }
}
