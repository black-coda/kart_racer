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
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import '../race/race_event_type.dart' as _i8c4rjuh;

/// A one-time race event. Only some fields apply to some event types:
/// countdownSeconds is set for countdown, playerId for lapCompleted,
/// finished and playerLeft.
abstract class RaceEvent
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  RaceEvent._({
    required this.type,
    this.playerId,
    this.countdownSeconds,
    this.lap,
  });

  factory RaceEvent({
    required _i8c4rjuh.RaceEventType type,
    String? playerId,
    int? countdownSeconds,
    int? lap,
  }) = _RaceEventImpl;

  factory RaceEvent.fromJson(Map<String, dynamic> jsonSerialization) {
    return RaceEvent(
      type: _i8c4rjuh.RaceEventType.fromJson(
        (jsonSerialization['type'] as String),
      ),
      playerId: jsonSerialization['playerId'] as String?,
      countdownSeconds: jsonSerialization['countdownSeconds'] as int?,
      lap: jsonSerialization['lap'] as int?,
    );
  }

  /// Which event happened.
  _i8c4rjuh.RaceEventType type;

  /// Player the event is about; null for countdown and start.
  String? playerId;

  /// Remaining countdown seconds; set for countdown events only.
  int? countdownSeconds;

  /// Laps completed by the player; set for lapCompleted events only.
  int? lap;

  /// Returns a shallow copy of this [RaceEvent]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  RaceEvent copyWith({
    _i8c4rjuh.RaceEventType? type,
    String? playerId,
    int? countdownSeconds,
    int? lap,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'RaceEvent',
      'type': type.toJson(),
      if (playerId != null) 'playerId': playerId,
      if (countdownSeconds != null) 'countdownSeconds': countdownSeconds,
      if (lap != null) 'lap': lap,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'RaceEvent',
      'type': type.toJson(),
      if (playerId != null) 'playerId': playerId,
      if (countdownSeconds != null) 'countdownSeconds': countdownSeconds,
      if (lap != null) 'lap': lap,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _RaceEventImpl extends RaceEvent {
  _RaceEventImpl({
    required _i8c4rjuh.RaceEventType type,
    String? playerId,
    int? countdownSeconds,
    int? lap,
  }) : super._(
         type: type,
         playerId: playerId,
         countdownSeconds: countdownSeconds,
         lap: lap,
       );

  /// Returns a shallow copy of this [RaceEvent]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  RaceEvent copyWith({
    _i8c4rjuh.RaceEventType? type,
    Object? playerId = _Undefined,
    Object? countdownSeconds = _Undefined,
    Object? lap = _Undefined,
  }) {
    return RaceEvent(
      type: type ?? this.type,
      playerId: playerId is String? ? playerId : this.playerId,
      countdownSeconds: countdownSeconds is int?
          ? countdownSeconds
          : this.countdownSeconds,
      lap: lap is int? ? lap : this.lap,
    );
  }
}
