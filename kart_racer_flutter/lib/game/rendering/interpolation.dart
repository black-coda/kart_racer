import 'dart:math' show pi;

import 'package:kart_racer_core/kart_racer_core.dart';
import 'package:vector_math/vector_math_64.dart';

/// Draws a state between two fixed simulation ticks (APP.md M3 task 3).
///
/// Pure and read-only: [from] and [to] are never modified. Position,
/// velocity and speed lerp linearly; heading takes the short way
/// around the ±π seam; the booleans switch to the end state.
VehicleState interpolateState(
  VehicleState from,
  VehicleState to,
  double alpha,
) {
  final t = alpha.clamp(0.0, 1.0).toDouble();
  return VehicleState(
    position: _lerp3(from.position, to.position, t),
    heading: from.heading + _shortestAngle(from.heading, to.heading) * t,
    speed: from.speed + (to.speed - from.speed) * t,
    velocity: _lerp3(from.velocity, to.velocity, t),
    drifting: to.drifting,
    boosting: to.boosting,
  );
}

Vector3 _lerp3(Vector3 a, Vector3 b, double t) => Vector3(
  a.x + (b.x - a.x) * t,
  a.y + (b.y - a.y) * t,
  a.z + (b.z - a.z) * t,
);

/// The signed shortest turn from [from] to [to], in (-π, π].
///
/// Dart's `%` is the Euclidean modulo: the result is never negative
/// for a positive divisor, which is exactly the fold this needs.
double _shortestAngle(double from, double to) {
  var delta = (to - from) % (2 * pi);
  if (delta > pi) delta -= 2 * pi;
  return delta;
}
