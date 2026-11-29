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

/// Refused join: the client's protocol version does not match the
/// server's. Thrown from the streaming join method; travels over the
/// stream as a typed error and closes the call.
abstract class ProtocolMismatch
    implements
        _isc.SerializableException,
        _isc.SerializableModel,
        _isc.ProtocolSerialization {
  ProtocolMismatch._({
    required this.message,
    required this.serverProtocolVersion,
  });

  factory ProtocolMismatch({
    required String message,
    required int serverProtocolVersion,
  }) = _ProtocolMismatchImpl;

  factory ProtocolMismatch.fromJson(Map<String, dynamic> jsonSerialization) {
    return ProtocolMismatch(
      message: jsonSerialization['message'] as String,
      serverProtocolVersion: jsonSerialization['serverProtocolVersion'] as int,
    );
  }

  /// What went wrong.
  String message;

  /// Protocol version the server speaks.
  int serverProtocolVersion;

  /// Returns a shallow copy of this [ProtocolMismatch]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  ProtocolMismatch copyWith({
    String? message,
    int? serverProtocolVersion,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ProtocolMismatch',
      'message': message,
      'serverProtocolVersion': serverProtocolVersion,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ProtocolMismatch',
      'message': message,
      'serverProtocolVersion': serverProtocolVersion,
    };
  }

  @override
  String toString() {
    return 'ProtocolMismatch(message: $message, serverProtocolVersion: $serverProtocolVersion)';
  }
}

class _ProtocolMismatchImpl extends ProtocolMismatch {
  _ProtocolMismatchImpl({
    required String message,
    required int serverProtocolVersion,
  }) : super._(
         message: message,
         serverProtocolVersion: serverProtocolVersion,
       );

  /// Returns a shallow copy of this [ProtocolMismatch]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  ProtocolMismatch copyWith({
    String? message,
    int? serverProtocolVersion,
  }) {
    return ProtocolMismatch(
      message: message ?? this.message,
      serverProtocolVersion:
          serverProtocolVersion ?? this.serverProtocolVersion,
    );
  }
}
