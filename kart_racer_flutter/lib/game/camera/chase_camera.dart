import 'dart:math' show cos, exp, pi, sin;

import 'package:kart_racer_core/kart_racer_core.dart';
import 'package:vector_math/vector_math_64.dart';

/// Third-person chase camera (APP.md M3 task 4).
///
/// Plain types only — no flutter_scene here. Each frame the renderer
/// adapter calls [update] with the interpolated state and the real
/// frame time, gets a [CameraPose] back, and writes it to its camera.
///
/// Two behaviors make the follow feel good:
///
/// * Smoothing — the ideal spot behind the kart is approached
///   exponentially, so small state jumps (a wall bounce) glide instead
///   of snapping. The share of the gap closed per frame is
///   `1 - e^(-dt/tau)`, which depends only on elapsed time, not on
///   frame rate: 60 Hz and 144 Hz converge alike. A long stall has a
///   large dt, so the camera snaps to the ideal and recovers.
/// * Look-ahead — the aim point sits ahead of the kart and further
///   ahead the faster it drives, so the driver sees where they go.
///
/// [update] advances with real frame time, never with `fixedDt`:
/// camera motion is presentation, not simulation.
class ChaseCamera {
  ChaseCamera({
    this.distance = 7,
    this.height = 3.5,
    this.targetHeight = 1,
    this.lookAheadBase = 3,
    this.lookAheadPerSpeed = 0.25,
    this.positionTau = 0.25,
    this.targetTau = 0.15,
    this.fovDegreesBase = 60,
    this.fovDegreesMax = 75,
    // Matches the default VehicleParams().topSpeed, so the widest FOV
    // arrives exactly at the kart's top speed.
    this.fovMaxSpeed = 20,
  });

  /// Meters behind the kart (horizontal), at [height] meters up.
  final double distance;
  final double height;

  /// Height of the aim point above the ground.
  final double targetHeight;

  /// Aim point: [lookAheadBase] meters ahead of the kart, plus
  /// [lookAheadPerSpeed] meters per m/s of speed.
  final double lookAheadBase;
  final double lookAheadPerSpeed;

  /// Time constants (seconds) of the exponential smoothing: the camera
  /// covers ~63% of the gap to the ideal per tau. The eye follows
  /// slower than the aim point, so turns feel stable but responsive.
  final double positionTau;
  final double targetTau;

  /// Vertical field of view: [fovDegreesBase] when stopped, growing
  /// linearly with speed to [fovDegreesMax] at [fovMaxSpeed].
  final double fovDegreesBase;
  final double fovDegreesMax;
  final double fovMaxSpeed;

  Vector3 _position = Vector3.zero();
  Vector3 _target = Vector3.zero();
  double _fovRadians = 0;
  bool _initialized = false;

  /// Advances the smoothing by [dt] real seconds and returns the pose
  /// to draw this frame. The first call snaps to the ideal pose (the
  /// camera must not glide in from somewhere else); a [dt] of zero or
  /// less keeps the current pose.
  CameraPose update(VehicleState state, double dt) {
    // Ideal pose: straight behind the kart, aiming ahead of it.
    // Heading convention from the core: 0 faces +Z, positive turns
    // toward +X, so forward is (sin, 0, cos).
    final forwardX = sin(state.heading);
    final forwardZ = cos(state.heading);
    final speed = state.speed.abs();

    final idealPosition = Vector3(
      state.position.x - forwardX * distance,
      height,
      state.position.z - forwardZ * distance,
    );
    final aim = lookAheadBase + lookAheadPerSpeed * speed;
    final idealTarget = Vector3(
      state.position.x + forwardX * aim,
      targetHeight,
      state.position.z + forwardZ * aim,
    );
    final speedShare = fovMaxSpeed > 0
        ? (speed / fovMaxSpeed).clamp(0.0, 1.0)
        : 1.0;
    final idealFov =
        (fovDegreesBase + (fovDegreesMax - fovDegreesBase) * speedShare) *
        pi /
        180;

    if (!_initialized) {
      _position = idealPosition;
      _target = idealTarget;
      _fovRadians = idealFov;
      _initialized = true;
    } else if (dt > 0) {
      _position =
          _position + (idealPosition - _position) * _smoothing(dt, positionTau);
      _target = _target + (idealTarget - _target) * _smoothing(dt, targetTau);
      _fovRadians += (idealFov - _fovRadians) * _smoothing(dt, targetTau);
    }

    // Fresh vectors: the caller may hold the pose while the next
    // update advances this one.
    return CameraPose(
      position: _position.clone(),
      target: _target.clone(),
      fovRadians: _fovRadians,
    );
  }

  /// Share of the remaining gap closed in [dt] seconds toward the time
  /// constant [tau]. Frame-rate independent by construction.
  static double _smoothing(double dt, double tau) => 1 - exp(-dt / tau);
}

/// Where the camera should be this frame: eye point, aim point and
/// vertical field of view in radians. Plain values; the renderer
/// adapter writes them onto its own camera type.
class CameraPose {
  const CameraPose({
    required this.position,
    required this.target,
    required this.fovRadians,
  });

  final Vector3 position;
  final Vector3 target;
  final double fovRadians;
}
