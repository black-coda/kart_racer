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

/// One tick of driver intent. Sent from the client to the server.
abstract class PlayerInput
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  PlayerInput._({
    required this.sequence,
    required this.tick,
    required this.throttle,
    required this.steering,
    required this.brake,
    required this.drift,
  });

  factory PlayerInput({
    required int sequence,
    required int tick,
    required double throttle,
    required double steering,
    required double brake,
    required bool drift,
  }) = _PlayerInputImpl;

  factory PlayerInput.fromJson(Map<String, dynamic> jsonSerialization) {
    return PlayerInput(
      sequence: jsonSerialization['sequence'] as int,
      tick: jsonSerialization['tick'] as int,
      throttle: (jsonSerialization['throttle'] as num).toDouble(),
      steering: (jsonSerialization['steering'] as num).toDouble(),
      brake: (jsonSerialization['brake'] as num).toDouble(),
      drift: _isc.BoolJsonExtension.fromJson(jsonSerialization['drift']),
    );
  }

  /// Input sequence number, counted per client from 0.
  int sequence;

  /// Client simulation tick that produced this input.
  int tick;

  /// Throttle from 0.0 to 1.0.
  double throttle;

  /// Steering from -1.0 (full left) to 1.0 (full right).
  double steering;

  /// Brake from 0.0 to 1.0.
  double brake;

  /// Whether the drift button is held.
  bool drift;

  /// Returns a shallow copy of this [PlayerInput]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  PlayerInput copyWith({
    int? sequence,
    int? tick,
    double? throttle,
    double? steering,
    double? brake,
    bool? drift,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'PlayerInput',
      'sequence': sequence,
      'tick': tick,
      'throttle': throttle,
      'steering': steering,
      'brake': brake,
      'drift': drift,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'PlayerInput',
      'sequence': sequence,
      'tick': tick,
      'throttle': throttle,
      'steering': steering,
      'brake': brake,
      'drift': drift,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _PlayerInputImpl extends PlayerInput {
  _PlayerInputImpl({
    required int sequence,
    required int tick,
    required double throttle,
    required double steering,
    required double brake,
    required bool drift,
  }) : super._(
         sequence: sequence,
         tick: tick,
         throttle: throttle,
         steering: steering,
         brake: brake,
         drift: drift,
       );

  /// Returns a shallow copy of this [PlayerInput]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  PlayerInput copyWith({
    int? sequence,
    int? tick,
    double? throttle,
    double? steering,
    double? brake,
    bool? drift,
  }) {
    return PlayerInput(
      sequence: sequence ?? this.sequence,
      tick: tick ?? this.tick,
      throttle: throttle ?? this.throttle,
      steering: steering ?? this.steering,
      brake: brake ?? this.brake,
      drift: drift ?? this.drift,
    );
  }
}
