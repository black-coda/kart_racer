import 'dart:math' show pi;

import 'package:flutter_test/flutter_test.dart';
import 'package:kart_racer/game/camera/chase_camera.dart';
import 'package:kart_racer_core/kart_racer_core.dart';
import 'package:vector_math/vector_math_64.dart';

void main() {
  VehicleState kart({double z = 0, double heading = 0, double speed = 0}) =>
      VehicleState(
        position: Vector3(0, 0, z),
        heading: heading,
        speed: speed,
        velocity: Vector3(0, 0, speed),
      );

  const frame = 1 / 60; // one 60 Hz frame in seconds

  group('ChaseCamera', () {
    test('first update snaps to the ideal pose behind the kart', () {
      final pose = ChaseCamera().update(kart(), frame);

      // Heading 0 faces +Z, so the eye sits 7 m toward -Z at 3.5 m up
      // and the aim point is 3 m ahead at 1 m up.
      expect(pose.position.x, 0);
      expect(pose.position.y, closeTo(3.5, 1e-9));
      expect(pose.position.z, closeTo(-7, 1e-9));
      expect(pose.target.x, 0);
      expect(pose.target.y, closeTo(1, 1e-9));
      expect(pose.target.z, closeTo(3, 1e-9));
      expect(pose.fovRadians, closeTo(pi / 3, 1e-9)); // 60 degrees
    });

    test('follows the heading convention: facing +X puts the eye at -X', () {
      // Heading pi/2 turns toward +X (core convention), so the camera
      // sits 7 m toward -X and aims 3 m toward +X.
      final pose = ChaseCamera().update(kart(heading: pi / 2), frame);

      expect(pose.position.x, closeTo(-7, 1e-9));
      expect(pose.position.z, closeTo(0, 1e-9));
      expect(pose.target.x, closeTo(3, 1e-9));
      expect(pose.target.z, closeTo(0, 1e-9));
    });

    test('smoothing eases toward the ideal instead of snapping', () {
      final camera = ChaseCamera();
      camera.update(kart(z: 0), frame); // eye at z = -7

      // The kart teleports 10 m forward; the ideal eye moves to z = 3,
      // but one frame only closes a share of the 10 m gap.
      final pose = camera.update(kart(z: 10), frame);
      expect(pose.position.z, greaterThan(-7));
      expect(pose.position.z, lessThan(3));
    });

    test('converges on the ideal pose after a few time constants', () {
      final camera = ChaseCamera();
      camera.update(kart(z: 0), frame);

      for (var i = 0; i < 120; i++) {
        camera.update(kart(z: 10), frame); // 2 s at 60 Hz, tau = 0.25 s
      }
      final pose = camera.update(kart(z: 10), frame);
      expect(pose.position.z, closeTo(3, 0.01));
      expect(pose.target.z, closeTo(13, 0.01));
    });

    test('look-ahead aims further the faster the kart drives', () {
      final stopped = ChaseCamera().update(kart(speed: 0), frame);
      final atTopSpeed = ChaseCamera().update(kart(speed: 20), frame);

      // Aim = 3 m base + 0.25 m per m/s: 3 m stopped, 8 m at 20 m/s.
      expect(stopped.target.z, closeTo(3, 1e-9));
      expect(atTopSpeed.target.z, closeTo(8, 1e-9));
      // The eye position does not depend on speed.
      expect(atTopSpeed.position.z, closeTo(stopped.position.z, 1e-9));
    });

    test('field of view widens with speed up to the cap', () {
      double fovAt(double speed) =>
          ChaseCamera().update(kart(speed: speed), frame).fovRadians;

      expect(fovAt(0), closeTo(60 * pi / 180, 1e-9));
      expect(fovAt(10), closeTo(67.5 * pi / 180, 1e-9));
      expect(fovAt(20), closeTo(75 * pi / 180, 1e-9));
      expect(fovAt(40), closeTo(75 * pi / 180, 1e-9), reason: 'capped');
    });

    test('a zero-dt frame keeps the pose and every value stays finite', () {
      final camera = ChaseCamera();
      final first = camera.update(kart(), 0); // first call snaps anyway
      final second = camera.update(kart(z: 100), 0); // no time passed

      expect(second.position.z, first.position.z);
      expect(second.target.z, first.target.z);
      expect(second.fovRadians, first.fovRadians);
      expect(second.position.x.isFinite, isTrue);
      expect(second.position.y.isFinite, isTrue);
      expect(second.target.z.isFinite, isTrue);
      expect(second.fovRadians.isFinite, isTrue);
    });

    test('never mutates the state it reads', () {
      final state = kart(z: 5, heading: 1, speed: 7);
      ChaseCamera().update(state, frame);
      expect(state.position.z, 5);
      expect(state.heading, 1);
      expect(state.speed, 7);
    });
  });
}
