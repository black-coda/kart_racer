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

/// Refused join: the room already holds its maximum number of
/// players. Thrown from the streaming join method; travels over the
/// stream as a typed error and closes the call.
abstract class RoomFull
    implements
        _isc.SerializableException,
        _isc.SerializableModel,
        _isc.ProtocolSerialization {
  RoomFull._({
    required this.message,
    required this.maxPlayers,
  });

  factory RoomFull({
    required String message,
    required int maxPlayers,
  }) = _RoomFullImpl;

  factory RoomFull.fromJson(Map<String, dynamic> jsonSerialization) {
    return RoomFull(
      message: jsonSerialization['message'] as String,
      maxPlayers: jsonSerialization['maxPlayers'] as int,
    );
  }

  /// What went wrong.
  String message;

  /// The room's player limit.
  int maxPlayers;

  /// Returns a shallow copy of this [RoomFull]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  RoomFull copyWith({
    String? message,
    int? maxPlayers,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'RoomFull',
      'message': message,
      'maxPlayers': maxPlayers,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'RoomFull',
      'message': message,
      'maxPlayers': maxPlayers,
    };
  }

  @override
  String toString() {
    return 'RoomFull(message: $message, maxPlayers: $maxPlayers)';
  }
}

class _RoomFullImpl extends RoomFull {
  _RoomFullImpl({
    required String message,
    required int maxPlayers,
  }) : super._(
         message: message,
         maxPlayers: maxPlayers,
       );

  /// Returns a shallow copy of this [RoomFull]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  RoomFull copyWith({
    String? message,
    int? maxPlayers,
  }) {
    return RoomFull(
      message: message ?? this.message,
      maxPlayers: maxPlayers ?? this.maxPlayers,
    );
  }
}
