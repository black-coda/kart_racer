import 'package:flutter_test/flutter_test.dart';
import 'package:kart_racer/game/simulation_host/fixed_step_loop.dart';

void main() {
  group('FixedStepLoop', () {
    test('one steady frame just over 1/30 s runs exactly one step', () {
      var steps = 0;
      final loop = FixedStepLoop(onFixedStep: () => steps++);
      // 33334 µs is one tick of 1/30 s rounded up (33333.33... µs).
      const frame = Duration(microseconds: 33334);

      for (var i = 0; i < 10; i++) {
        expect(loop.advance(frame), 1, reason: 'frame $i must run one step');
      }
      expect(steps, 10);
      expect(loop.alpha, inInclusiveRange(0.0, 1.0));
      expect(loop.alpha, lessThan(1.0));
    });

    test('a 60 Hz frame rate averages 30 steps per simulated second', () {
      var steps = 0;
      final loop = FixedStepLoop(onFixedStep: () => steps++);
      const frame = Duration(microseconds: 16667); // 60 Hz

      for (var i = 0; i < 60; i++) {
        loop.advance(frame);
      }
      expect(steps, 30);
    });

    test('a long stall runs at most maxCatchUpSteps and drops the backlog', () {
      var steps = 0;
      final loop = FixedStepLoop(
        onFixedStep: () => steps++,
        maxCatchUpSteps: 5,
      );

      // 500 ms would demand 15 steps; the cap allows 5 only.
      expect(loop.advance(const Duration(milliseconds: 500)), 5);
      expect(steps, 5);
      expect(loop.alpha, lessThan(1.0), reason: 'backlog was dropped');

      // The next normal frame is normal: nothing left to repay.
      expect(loop.advance(const Duration(microseconds: 33334)), 1);
      expect(steps, 6);
    });

    test('alpha stays in [0, 1) for uneven frames', () {
      final loop = FixedStepLoop(onFixedStep: () {});
      const frames = [
        Duration(milliseconds: 5),
        Duration(microseconds: 40000),
        Duration(microseconds: 1234),
        Duration(milliseconds: 90),
        Duration.zero,
        Duration(milliseconds: 333),
      ];

      for (final frame in frames) {
        loop.advance(frame);
        expect(
          loop.alpha,
          inInclusiveRange(0.0, 1.0),
          reason: 'after $frame',
        );
        expect(loop.alpha, lessThan(1.0), reason: 'after $frame');
      }
    });

    testWidgets('a Ticker drives the loop at 30 steps per second', (
      tester,
    ) async {
      var steps = 0;
      final loop = FixedStepLoop(onFixedStep: () => steps++);
      addTearDown(loop.stop);

      loop.start();
      // The first tick after start reports zero elapsed time.
      await tester.pump();
      expect(steps, 0);

      await tester.pump(const Duration(milliseconds: 100));
      expect(steps, 3, reason: '100 ms holds three 1/30 s steps');

      await tester.pump(const Duration(milliseconds: 100));
      expect(steps, 6);
    });
  });
}
