/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:kart_racer_server/src/generated/protocol.dart' as _io6mabor;
import 'package:serverpod/serverpod.dart' as _is;
import '../race/player_snapshot.dart' as _io1mhvqf;

/// One server tick of game state. Sent from the server to the clients.
abstract class RaceSnapshot
    implements _is.SerializableModel, _is.ProtocolSerialization {
  RaceSnapshot._({
    required this.serverTick,
    required this.players,
  });

  factory RaceSnapshot({
    required int serverTick,
    required List<_io1mhvqf.PlayerSnapshot> players,
  }) = _RaceSnapshotImpl;

  factory RaceSnapshot.fromJson(Map<String, dynamic> jsonSerialization) {
    return RaceSnapshot(
      serverTick: jsonSerialization['serverTick'] as int,
      players: _io6mabor.Protocol().deserialize<List<_io1mhvqf.PlayerSnapshot>>(
        jsonSerialization['players'],
      ),
    );
  }

  /// Server simulation tick, counted from room start.
  int serverTick;

  /// State of every kart in the room.
  List<_io1mhvqf.PlayerSnapshot> players;

  /// Returns a shallow copy of this [RaceSnapshot]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  RaceSnapshot copyWith({
    int? serverTick,
    List<_io1mhvqf.PlayerSnapshot>? players,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'RaceSnapshot',
      'serverTick': serverTick,
      'players': players.toJson(valueToJson: (v) => v.toJson()),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'RaceSnapshot',
      'serverTick': serverTick,
      'players': players.toJson(valueToJson: (v) => v.toJsonForProtocol()),
    };
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _RaceSnapshotImpl extends RaceSnapshot {
  _RaceSnapshotImpl({
    required int serverTick,
    required List<_io1mhvqf.PlayerSnapshot> players,
  }) : super._(
         serverTick: serverTick,
         players: players,
       );

  /// Returns a shallow copy of this [RaceSnapshot]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  RaceSnapshot copyWith({
    int? serverTick,
    List<_io1mhvqf.PlayerSnapshot>? players,
  }) {
    return RaceSnapshot(
      serverTick: serverTick ?? this.serverTick,
      players: players ?? this.players.map((e0) => e0.copyWith()).toList(),
    );
  }
}
