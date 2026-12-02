import 'dart:math' show atan2, pi, sqrt;

import 'package:kart_racer_core/kart_racer_core.dart';
import 'package:vector_math/vector_math_64.dart';

/// Look-ahead distance of the bot controller in meters: how far along
/// the centerline a bot looks when choosing where to steer. The M3
/// task 8 tuning pass adjusts it.
const double botLookAhead = 8;

/// Pure-pursuit controller (APP.md M3 task 7): steer toward a point
/// [botLookAhead] meters along the centerline, shifted into [lane].
///
/// Pure function of the kart's state and the track — no clock, no
/// random, so the same state always yields the same input (hard rule
/// 5). Bots differ only in their state and lane.
VehicleInput botInput(
  VehicleState state,
  TrackData track, {
  required double lane,
}) {
  final projection = projectToCenterline(track, state.position);
  final arc = arcLengthAt(track, projection);
  final aimArc = arc + botLookAhead;
  final aim = pointAtArc(track, aimArc);

  // The lane offset uses the tangent AT the aim point, not at the
  // kart: over the look-ahead distance on a curve the two tangents
  // differ by the curve's rotation. Finite difference across the
  // aim arc; pointAtArc wraps, so the seam works too.
  final tangent =
      pointAtArc(track, aimArc + 0.5) - pointAtArc(track, aimArc - 0.5);
  // Left of travel for direction (dx, dz) is (dz, 0, -dx): the
  // inverse of the right normal the wall offset uses. Zero-length on
  // a degenerate track would make normalize() produce NaN, so scale
  // manually and fall back to the bare centerline point.
  final leftLength = sqrt(tangent.z * tangent.z + tangent.x * tangent.x);
  final target = leftLength < 1e-9
      ? aim
      : aim +
            Vector3(
              tangent.z * lane / leftLength,
              0,
              -tangent.x * lane / leftLength,
            );

  final desired = atan2(
    target.x - state.position.x,
    target.z - state.position.z,
  );
  final error = _wrapPi(desired - state.heading);

  return VehicleInput(
    // Full throttle on the line; crawl back only when badly off it
    // (more than ~70 degrees of heading error), so a bot that gets
    // knocked wide does not spiral further away. Tuning is task 8.
    throttle: error.abs() > 1.2 ? 0.3 : 1.0,
    // Positive steering raises the heading (core's step law), so a
    // positive error needs positive steering: gain 2 reaches full
    // lock at a 0.55 rad heading error.
    steering: (error * 2.0).clamp(-1.0, 1.0),
    brake: 0,
    drift: false,
  );
}

/// One bot racer: its own kart state advanced by the same core [step]
/// the player uses, its own lane, its own lap progress.
class BotRacer {
  BotRacer({required this.lane, required VehicleState initial})
    : previous = initial,
      current = initial;

  /// Lateral aim offset from the centerline in meters; positive is
  /// left of travel. Keeps bots from fighting over a single line.
  final double lane;

  /// State at the previous and current fixed step — the same pair the
  /// player's renderer interpolates between.
  VehicleState previous;
  VehicleState current;

  /// Lap and checkpoint progress under the same rules as the player.
  RaceState race = RaceState();

  /// Wall contacts so far. The tuning pass reads it as a controller
  /// quality signal: a bot that rides the wall is mis-tuned.
  int wallHits = 0;

  /// One fixed step: read the controller, run the core step, apply
  /// the wall response (same order as the host, CHANGELOG M1 step 6),
  /// update lap progress. Deterministic: same states, same result.
  void advance(TrackData track, VehicleParams params) {
    previous = current;
    final wall = resolveWallCollision(
      step(current, botInput(current, track, lane: lane), params, fixedDt),
      track,
      params,
    );
    current = wall.state;
    if (wall.hit) wallHits++;
    race = updateRaceProgress(race, current.position, track);
  }
}

/// Ranking score for any racer, player or bot: completed laps first,
/// then arc progress. Bigger is further ahead; ties score equal.
double raceScore(RaceState race, TrackData track) =>
    race.lap * loopLength(track) + (race.progress ?? 0);

/// Wraps to (-pi, pi] so the controller takes the short way around.
/// Dart's `%` is Euclidean (never negative for a positive divisor),
/// so one fold suffices — the same fold as the renderer's heading
/// interpolation.
double _wrapPi(double angle) {
  var a = angle % (2 * pi);
  if (a > pi) a -= 2 * pi;
  return a;
}
