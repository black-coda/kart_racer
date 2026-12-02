import 'package:kart_racer_core/kart_racer_core.dart';
import 'package:vector_math/vector_math_64.dart';

/// A closed ribbon of quads as flat arrays: [positions] and [normals]
/// as x,y,z triplets, [indices] as triangle triples.
///
/// Pure data, no flutter_scene: tests can verify the geometry without
/// a GPU. Triangles are wound counter-clockwise around the outward
/// normal (glTF convention), which is what flutter_scene's
/// [GeometryBuilder] documents — a wrong winding gets the triangle
/// culled and the track disappears.
class TrackRibbon {
  const TrackRibbon({
    required this.positions,
    required this.normals,
    required this.indices,
  });

  final List<double> positions;
  final List<double> normals;
  final List<int> indices;

  int get vertexCount => positions.length ~/ 3;

  int get triangleCount => indices.length ~/ 3;
}

/// Road surface between the two wall loops, lifted [y] above the
/// ground plane to avoid z-fighting with it.
///
/// Generated from [TrackData] itself (APP.md M3 task 5): the visuals
/// are derived from the gameplay data, so they cannot disagree —
/// never the other way around (hard rule 6).
TrackRibbon buildRoadRibbon(TrackData track, {double y = 0.02}) {
  final left = track.leftWall;
  final right = track.rightWall;
  final n = left.length;
  final up = Vector3(0, 1, 0);
  final positions = <double>[];
  final normals = <double>[];
  final indices = <int>[];

  // Closed loop: the last quad wraps from the final point back to the
  // first, exactly like the centerline closes.
  for (var i = 0; i < n; i++) {
    final j = (i + 1) % n;
    final a = _onPlane(left[i], y);
    final b = _onPlane(right[i], y);
    final c = _onPlane(right[j], y);
    final d = _onPlane(left[j], y);
    final first = positions.length ~/ 3;
    _vertex(positions, normals, a, up);
    _vertex(positions, normals, b, up);
    _vertex(positions, normals, c, up);
    _vertex(positions, normals, d, up);
    _emitQuad(indices, first, a, b, c, up);
  }
  return TrackRibbon(positions: positions, normals: normals, indices: indices);
}

/// Vertical barrier along [base] (one wall loop), from the ground up
/// to [height] meters, facing away from the road ([center], the
/// centerline the wall was offset from).
///
/// Each vertex carries the outward direction of its own wall point,
/// so lighting follows the curve; the winding of each quad is chosen
/// from the average of its two outward directions.
TrackRibbon buildWallRibbon({
  required List<Vector3> base,
  required List<Vector3> center,
  double height = 0.6,
}) {
  final n = base.length;
  final positions = <double>[];
  final normals = <double>[];
  final indices = <int>[];

  for (var i = 0; i < n; i++) {
    final j = (i + 1) % n;
    final outwardI = _outward(base[i], center[i]);
    final outwardJ = _outward(base[j], center[j]);
    // Unnormalized on purpose: only the direction matters for the
    // winding decision below.
    final faceNormal = outwardI + outwardJ;

    final bottomI = _onPlane(base[i], 0);
    final topI = _onPlane(base[i], height);
    final bottomJ = _onPlane(base[j], 0);
    final topJ = _onPlane(base[j], height);

    final first = positions.length ~/ 3;
    _vertex(positions, normals, bottomI, outwardI);
    _vertex(positions, normals, topI, outwardI);
    _vertex(positions, normals, topJ, outwardJ);
    _vertex(positions, normals, bottomJ, outwardJ);
    _emitQuad(indices, first, bottomI, topI, topJ, faceNormal);
  }
  return TrackRibbon(positions: positions, normals: normals, indices: indices);
}

Vector3 _onPlane(Vector3 point, double y) => Vector3(point.x, y, point.z);

/// Direction from the road centerline out through the wall point: the
/// wall was created by offsetting the centerline, so this difference
/// is the facing. Zero when the wall sits on the centerline, which
/// means broken track data — tests catch it as a non-unit normal.
Vector3 _outward(Vector3 wallPoint, Vector3 centerPoint) {
  final d = wallPoint - centerPoint;
  d.y = 0;
  if (d.length < 1e-9) return Vector3.zero();
  return d.normalized();
}

void _vertex(
  List<double> positions,
  List<double> normals,
  Vector3 position,
  Vector3 normal,
) {
  positions
    ..add(position.x)
    ..add(position.y)
    ..add(position.z);
  normals
    ..add(normal.x)
    ..add(normal.y)
    ..add(normal.z);
}

/// Appends the two triangles of the quad whose first three corners are
/// [p0], [p1], [p2] (the fourth follows in the position list), wound
/// so the face looks along [faceNormal]. Winding matters: glTF front
/// faces are counter-clockwise, and a clockwise triangle is culled.
void _emitQuad(
  List<int> indices,
  int base,
  Vector3 p0,
  Vector3 p1,
  Vector3 p2,
  Vector3 faceNormal,
) {
  final geometric = (p1 - p0).cross(p2 - p0);
  if (geometric.dot(faceNormal) >= 0) {
    indices
      ..add(base)
      ..add(base + 1)
      ..add(base + 2)
      ..add(base)
      ..add(base + 2)
      ..add(base + 3);
  } else {
    indices
      ..add(base)
      ..add(base + 2)
      ..add(base + 1)
      ..add(base)
      ..add(base + 3)
      ..add(base + 2);
  }
}
