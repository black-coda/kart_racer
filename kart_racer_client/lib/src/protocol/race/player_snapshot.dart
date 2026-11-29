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
import 'package:kart_racer_client/src/protocol/protocol.dart' as _it7857x2;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import '../race/vec3.dart' as _imkzfisx;

/// The server's view of one kart at one server tick.
abstract class PlayerSnapshot
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  PlayerSnapshot._({
    required this.playerId,
    required this.lastProcessedInputSequence,
    required this.position,
    required this.heading,
    required this.velocity,
    required this.lap,
    required this.nextCheckpoint,
  });

  factory PlayerSnapshot({
    required String playerId,
    required int lastProcessedInputSequence,
    required _imkzfisx.Vec3 position,
    required double heading,
    required _imkzfisx.Vec3 velocity,
    required int lap,
    required int nextCheckpoint,
  }) = _PlayerSnapshotImpl;

  factory PlayerSnapshot.fromJson(Map<String, dynamic> jsonSerialization) {
    return PlayerSnapshot(
      playerId: jsonSerialization['playerId'] as String,
      lastProcessedInputSequence:
          jsonSerialization['lastProcessedInputSequence'] as int,
      position: _it7857x2.Protocol().deserialize<_imkzfisx.Vec3>(
        jsonSerialization['position'],
      ),
      heading: (jsonSerialization['heading'] as num).toDouble(),
      velocity: _it7857x2.Protocol().deserialize<_imkzfisx.Vec3>(
        jsonSerialization['velocity'],
      ),
      lap: jsonSerialization['lap'] as int,
      nextCheckpoint: jsonSerialization['nextCheckpoint'] as int,
    );
  }

  /// Stable id of the player controlling this kart.
  String playerId;

  /// Highest input sequence number the server processed for this player.
  int lastProcessedInputSequence;

  /// Kart position in world space.
  _imkzfisx.Vec3 position;

  /// Yaw about +Y in radians: 0 faces +Z, positive turns toward +X.
  double heading;

  /// World-space velocity in meters per second.
  _imkzfisx.Vec3 velocity;

  /// Completed laps.
  int lap;

  /// Index of the next checkpoint for this player.
  int nextCheckpoint;

  /// Returns a shallow copy of this [PlayerSnapshot]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  PlayerSnapshot copyWith({
    String? playerId,
    int? lastProcessedInputSequence,
    _imkzfisx.Vec3? position,
    double? heading,
    _imkzfisx.Vec3? velocity,
    int? lap,
    int? nextCheckpoint,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'PlayerSnapshot',
      'playerId': playerId,
      'lastProcessedInputSequence': lastProcessedInputSequence,
      'position': position.toJson(),
      'heading': heading,
      'velocity': velocity.toJson(),
      'lap': lap,
      'nextCheckpoint': nextCheckpoint,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'PlayerSnapshot',
      'playerId': playerId,
      'lastProcessedInputSequence': lastProcessedInputSequence,
      'position': position.toJsonForProtocol(),
      'heading': heading,
      'velocity': velocity.toJsonForProtocol(),
      'lap': lap,
      'nextCheckpoint': nextCheckpoint,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _PlayerSnapshotImpl extends PlayerSnapshot {
  _PlayerSnapshotImpl({
    required String playerId,
    required int lastProcessedInputSequence,
    required _imkzfisx.Vec3 position,
    required double heading,
    required _imkzfisx.Vec3 velocity,
    required int lap,
    required int nextCheckpoint,
  }) : super._(
         playerId: playerId,
         lastProcessedInputSequence: lastProcessedInputSequence,
         position: position,
         heading: heading,
         velocity: velocity,
         lap: lap,
         nextCheckpoint: nextCheckpoint,
       );

  /// Returns a shallow copy of this [PlayerSnapshot]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  PlayerSnapshot copyWith({
    String? playerId,
    int? lastProcessedInputSequence,
    _imkzfisx.Vec3? position,
    double? heading,
    _imkzfisx.Vec3? velocity,
    int? lap,
    int? nextCheckpoint,
  }) {
    return PlayerSnapshot(
      playerId: playerId ?? this.playerId,
      lastProcessedInputSequence:
          lastProcessedInputSequence ?? this.lastProcessedInputSequence,
      position: position ?? this.position.copyWith(),
      heading: heading ?? this.heading,
      velocity: velocity ?? this.velocity.copyWith(),
      lap: lap ?? this.lap,
      nextCheckpoint: nextCheckpoint ?? this.nextCheckpoint,
    );
  }
}
