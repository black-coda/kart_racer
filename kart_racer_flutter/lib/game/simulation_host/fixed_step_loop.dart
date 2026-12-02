import 'package:flutter/scheduler.dart';
import 'package:kart_racer_core/kart_racer_core.dart';

/// Fixed-step simulation host (APP.md M3 task 1).
///
/// A [Ticker] reports real frame time, which is irregular. The
/// accumulator converts it into exactly-[fixedDt] simulation steps:
/// fast frames run zero steps, slow frames run two. What stays in the
/// accumulator is [alpha], the interpolation factor the renderer will
/// use to draw motion between two simulation states.
class FixedStepLoop {
  FixedStepLoop({required this.onFixedStep, this.maxCatchUpSteps = 5});

  /// Runs once per fixed simulation step, in simulation order.
  final void Function() onFixedStep;

  /// Upper bound of steps one frame may run. A long stall would
  /// otherwise demand ever more catch-up steps and never recover
  /// (spiral of death); past the cap the loop drops the backlog:
  /// simulated time is lost, real time is kept.
  final int maxCatchUpSteps;

  late final Ticker _ticker = Ticker(_onTick);

  double _accumulator = 0;
  Duration _lastElapsed = Duration.zero;

  /// Starts the ticker. Does nothing while it already runs.
  void start() {
    // Ticker elapsed restarts from zero on each start, so the delta
    // base must restart too.
    _lastElapsed = Duration.zero;
    if (!_ticker.isActive) {
      _ticker.start();
    }
  }

  /// Stops the ticker. The accumulator keeps its value, so the next
  /// start continues from the same phase.
  void stop() => _ticker.stop();

  void _onTick(Duration elapsed) {
    advance(elapsed - _lastElapsed);
    _lastElapsed = elapsed;
  }

  /// Runs zero or more fixed steps for one frame of [frameTime] and
  /// returns how many steps ran. Public so tests can drive frames
  /// without a scheduler binding.
  int advance(Duration frameTime) {
    _accumulator += frameTime.inMicroseconds / 1e6;
    var steps = 0;
    while (_accumulator >= fixedDt) {
      if (steps >= maxCatchUpSteps) {
        // Drop the backlog instead of spiraling. The remainder keeps
        // the phase, so the next frame is a normal frame again.
        _accumulator %= fixedDt;
        break;
      }
      onFixedStep();
      _accumulator -= fixedDt;
      steps++;
    }
    return steps;
  }

  /// Interpolation factor for the current frame: 0.0 up to (not
  /// including) 1.0 of the way from the last fixed state to the next.
  double get alpha => _accumulator / fixedDt;
}
