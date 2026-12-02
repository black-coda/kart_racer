import 'package:flutter_scene/scene.dart';
import 'package:vector_math/vector_math.dart' as vm;

import 'track_ribbon.dart';

/// Turns a pure [TrackRibbon] into a flutter_scene node.
///
/// This is a float64 → float32 conversion point, the same one the kart
/// view uses (recorded in M1): ribbon data comes from core types as
/// float64, flutter_scene stores float32, so every value crosses by
/// construction here, never by aliasing.
Node trackNode(TrackRibbon ribbon, {required vm.Vector4 color}) {
  // No dedup: every quad keeps its own four vertices, so each carries
  // exactly its authored normal (shared vertices would inherit the
  // first normal they were added with).
  final builder = GeometryBuilder(deduplicate: false);
  for (var v = 0; v < ribbon.vertexCount; v++) {
    final p = v * 3;
    builder.normal(
      vm.Vector3(
        ribbon.normals[p],
        ribbon.normals[p + 1],
        ribbon.normals[p + 2],
      ),
    );
    builder.addVertex(
      vm.Vector3(
        ribbon.positions[p],
        ribbon.positions[p + 1],
        ribbon.positions[p + 2],
      ),
    );
  }
  for (var t = 0; t < ribbon.triangleCount; t++) {
    final i = t * 3;
    builder.addTriangle(
      ribbon.indices[i],
      ribbon.indices[i + 1],
      ribbon.indices[i + 2],
    );
  }
  return Node(
    mesh: Mesh(
      builder.build(),
      PhysicallyBasedMaterial()..baseColorFactor = color,
    ),
  );
}
