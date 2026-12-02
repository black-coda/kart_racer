import 'dart:math' show pi;

import 'package:flutter_test/flutter_test.dart';
import 'package:kart_racer/game/rendering/interpolation.dart';
import 'package:kart_racer_core/kart_racer_core.dart';
import 'package:vector_math/vector_math_64.dart';

void main() {
  VehicleState stateAt(
    double x,
    double heading, {
    double speed = 0,
    bool drifting = false,
    bool boosting = false,
  }) => VehicleState(
    position: Vector3(x, 0, 0),
    heading: heading,
    speed: speed,
    velocity: Vector3(speed, 0, 0),
    drifting: drifting,
    boosting: boosting,
  );

  group('interpolateState', () {
    test('alpha 0 returns the from state, alpha 1 the to state', () {
      final from = stateAt(2, 0.5, speed: 3);
      final to = stateAt(6, 1.5, speed: 9);

      final start = interpolateState(from, to, 0);
      expect(start.position.x, 2);
      expect(start.heading, 0.5);
      expect(start.speed, 3);

      final end = interpolateState(from, to, 1);
      expect(end.position.x, 6);
      expect(end.heading, 1.5);
      expect(end.speed, 9);
    });

    test('alpha 0.5 is the midpoint of position, speed and heading', () {
      final mid = interpolateState(
        stateAt(2, 0, speed: 3),
        stateAt(6, 2, speed: 9),
        0.5,
      );
      expect(mid.position.x, 4);
      expect(mid.heading, 1);
      expect(mid.speed, 6);
      expect(mid.velocity.x, 6);
    });

    test('heading takes the short way across the ±π seam', () {
      // 3.0 rad to -3.0 rad: the short path crosses +π (6.283 - 6 =
      // 0.283 rad of travel), the long way would pass through 0.
      final mid = interpolateState(stateAt(0, 3.0), stateAt(0, -3.0), 0.5);
      expect(mid.heading, closeTo(pi, 1e-9));
      expect(mid.heading.abs(), greaterThan(3.0));
    });

    test('booleans switch to the end state', () {
      final from = stateAt(0, 0);
      final to = stateAt(0, 0, drifting: true, boosting: true);
      final mid = interpolateState(from, to, 0.1);
      expect(mid.drifting, isTrue);
      expect(mid.boosting, isTrue);
    });

    test('never mutates its inputs', () {
      final from = stateAt(1, 0, speed: 5);
      final to = stateAt(9, 2, speed: 7);
      interpolateState(from, to, 0.5);
      expect(from.position.x, 1);
      expect(from.heading, 0);
      expect(from.speed, 5);
      expect(to.position.x, 9);
      expect(to.heading, 2);
      expect(to.speed, 7);
    });
  });
}
