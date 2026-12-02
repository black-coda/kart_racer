import 'package:flutter_test/flutter_test.dart';
import 'package:kart_racer/game/rendering/track_ribbon.dart';
import 'package:kart_racer_core/kart_racer_core.dart';
import 'package:vector_math/vector_math_64.dart';

void main() {
  final track = buildTestTrack();

  Vector3 positionAt(TrackRibbon ribbon, int vertex) {
    final p = vertex * 3;
    return Vector3(
      ribbon.positions[p],
      ribbon.positions[p + 1],
      ribbon.positions[p + 2],
    );
  }

  Vector3 normalAt(TrackRibbon ribbon, int vertex) {
    final p = vertex * 3;
    return Vector3(
      ribbon.normals[p],
      ribbon.normals[p + 1],
      ribbon.normals[p + 2],
    );
  }

  /// Geometric face normal of triangle [t] by the right-hand rule —
  /// what the renderer compares against the winding convention.
  Vector3 triangleNormal(TrackRibbon ribbon, int t) {
    final i = t * 3;
    final a = positionAt(ribbon, ribbon.indices[i]);
    final b = positionAt(ribbon, ribbon.indices[i + 1]);
    final c = positionAt(ribbon, ribbon.indices[i + 2]);
    return (b - a).cross(c - a);
  }

  group('buildRoadRibbon', () {
    test('one quad per centerline point, closing the loop', () {
      final road = buildRoadRibbon(track);
      final n = track.centerline.length;

      expect(track.leftWall.length, n, reason: 'walls align with centerline');
      expect(track.rightWall.length, n);
      expect(road.vertexCount, 4 * n);
      expect(road.triangleCount, 2 * n);
      expect(road.indices.length, 6 * n);
    });

    test('every vertex sits on a wall loop point, lifted 2 cm', () {
      final road = buildRoadRibbon(track);
      for (var v = 0; v < road.vertexCount; v++) {
        final p = positionAt(road, v);
        expect(p.y, closeTo(0.02, 1e-12), reason: 'vertex $v');
        expect(p.y, isNot(equals(0)), reason: 'no z-fighting with ground');
      }
      // First quad: left[0], right[0], right[1], left[1].
      expect(positionAt(road, 0).x, track.leftWall[0].x);
      expect(positionAt(road, 0).z, track.leftWall[0].z);
      expect(positionAt(road, 1).x, track.rightWall[0].x);
      expect(positionAt(road, 2).x, track.rightWall[1].x);
      expect(positionAt(road, 3).x, track.leftWall[1].x);
      // The last quad wraps back to the first point (closed loop).
      final last = 4 * (track.centerline.length - 1) + 3;
      expect(positionAt(road, last).x, track.leftWall[0].x);
      expect(positionAt(road, last).z, track.leftWall[0].z);
    });

    test('normals point up and every triangle is wound to face up', () {
      final road = buildRoadRibbon(track);
      for (var v = 0; v < road.vertexCount; v++) {
        final n = normalAt(road, v);
        expect(n.x, 0, reason: 'vertex $v');
        expect(n.y, 1, reason: 'vertex $v');
        expect(n.z, 0, reason: 'vertex $v');
      }
      for (var t = 0; t < road.triangleCount; t++) {
        // Counter-clockwise seen from above: a downward face would be
        // culled and the road would vanish.
        expect(
          triangleNormal(road, t).y,
          greaterThan(0),
          reason: 'triangle $t must face up',
        );
      }
    });
  });

  group('buildWallRibbon', () {
    test('one quad per wall point, from the ground to 0.6 m', () {
      final wall = buildWallRibbon(
        base: track.leftWall,
        center: track.centerline,
      );
      final n = track.leftWall.length;

      expect(wall.vertexCount, 4 * n);
      expect(wall.triangleCount, 2 * n);
      var minY = double.infinity;
      var maxY = double.negativeInfinity;
      for (var v = 0; v < wall.vertexCount; v++) {
        final y = positionAt(wall, v).y;
        if (y < minY) minY = y;
        if (y > maxY) maxY = y;
      }
      expect(minY, closeTo(0, 1e-12));
      expect(maxY, closeTo(0.6, 1e-12));
    });

    test('normals are unit, horizontal and face away from the road', () {
      for (final side in [
        (base: track.leftWall, name: 'left'),
        (base: track.rightWall, name: 'right'),
      ]) {
        final wall = buildWallRibbon(
          base: side.base,
          center: track.centerline,
        );
        for (var v = 0; v < wall.vertexCount; v++) {
          final normal = normalAt(wall, v);
          expect(normal.length, closeTo(1, 1e-9), reason: '${side.name} $v');
          expect(normal.y, closeTo(0, 1e-9), reason: '${side.name} $v');

          // Vertices 0/1 of a quad belong to wall point i, vertices
          // 2/3 to point i+1; the wall point was offset outward from
          // its centerline point, so the normal must point the same
          // way — not back at the road.
          final quad = v ~/ 4;
          final pointIndex = v % 4 >= 2
              ? (quad + 1) % track.centerline.length
              : quad;
          final point = positionAt(wall, v);
          final center = track.centerline[pointIndex];
          final outward = Vector3(point.x - center.x, 0, point.z - center.z);
          expect(
            normal.dot(outward.normalized()),
            greaterThan(0),
            reason: '${side.name} vertex $v faces the road',
          );
        }
      }
    });

    test('every triangle is wound to face its own outward direction', () {
      for (final base in [track.leftWall, track.rightWall]) {
        final wall = buildWallRibbon(base: base, center: track.centerline);
        for (var t = 0; t < wall.triangleCount; t++) {
          final outward = normalAt(wall, wall.indices[t * 3]);
          expect(
            triangleNormal(wall, t).dot(outward),
            greaterThan(0),
            reason: 'triangle $t would be culled with the wrong winding',
          );
        }
      }
    });
  });

  test('the builders never modify the track data', () {
    final before = [
      for (final p in track.centerline) (p.x, p.y, p.z),
      for (final p in track.leftWall) (p.x, p.y, p.z),
      for (final p in track.rightWall) (p.x, p.y, p.z),
    ];
    buildRoadRibbon(track);
    buildWallRibbon(base: track.leftWall, center: track.centerline);
    buildWallRibbon(base: track.rightWall, center: track.centerline);
    final after = [
      for (final p in track.centerline) (p.x, p.y, p.z),
      for (final p in track.leftWall) (p.x, p.y, p.z),
      for (final p in track.rightWall) (p.x, p.y, p.z),
    ];
    expect(after, before);
  });
}
