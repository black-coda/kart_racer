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

/// A 3D point or direction on the wire.
/// Axes match the core package: X right, Y up, Z forward; units are meters.
abstract class Vec3
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  Vec3._({
    required this.x,
    required this.y,
    required this.z,
  });

  factory Vec3({
    required double x,
    required double y,
    required double z,
  }) = _Vec3Impl;

  factory Vec3.fromJson(Map<String, dynamic> jsonSerialization) {
    return Vec3(
      x: (jsonSerialization['x'] as num).toDouble(),
      y: (jsonSerialization['y'] as num).toDouble(),
      z: (jsonSerialization['z'] as num).toDouble(),
    );
  }

  /// Position along the X axis in meters.
  double x;

  /// Position along the Y axis in meters.
  double y;

  /// Position along the Z axis in meters.
  double z;

  /// Returns a shallow copy of this [Vec3]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  Vec3 copyWith({
    double? x,
    double? y,
    double? z,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Vec3',
      'x': x,
      'y': y,
      'z': z,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Vec3',
      'x': x,
      'y': y,
      'z': z,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Vec3Impl extends Vec3 {
  _Vec3Impl({
    required double x,
    required double y,
    required double z,
  }) : super._(
         x: x,
         y: y,
         z: z,
       );

  /// Returns a shallow copy of this [Vec3]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  Vec3 copyWith({
    double? x,
    double? y,
    double? z,
  }) {
    return Vec3(
      x: x ?? this.x,
      y: y ?? this.y,
      z: z ?? this.z,
    );
  }
}
