import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kart_racer/game/input/input_source.dart';
import 'package:kart_racer/game/input/keyboard_input.dart';
import 'package:kart_racer/game/input/touch_input.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('TouchInputSource', () {
    test('starts neutral', () {
      final input = TouchInputSource().read();
      expect(input.throttle, 0);
      expect(input.brake, 0);
      expect(input.steering, 0);
      expect(input.drift, isFalse);
    });

    test('hold flags map to VehicleInput and clear again', () {
      final source = TouchInputSource();
      source.setThrottle(true);
      source.setSteerRight(true);
      source.setDrift(true);
      var input = source.read();
      expect(input.throttle, 1);
      expect(input.steering, 1);
      expect(input.drift, isTrue);

      source.setThrottle(false);
      source.setSteerRight(false);
      source.setDrift(false);
      source.setSteerLeft(true);
      input = source.read();
      expect(input.throttle, 0);
      expect(input.steering, -1);
      expect(input.drift, isFalse);
    });

    test('both steering sides pressed cancel out', () {
      final source = TouchInputSource();
      source.setSteerLeft(true);
      source.setSteerRight(true);
      expect(source.read().steering, 0);
    });

    test('keyboard and touch both satisfy InputSource with neutral input', () {
      final sources = <InputSource>[KeyboardInputSource(), TouchInputSource()];
      for (final source in sources) {
        final input = source.read();
        expect(input.throttle, 0, reason: '$source');
        expect(input.brake, 0, reason: '$source');
        expect(input.steering, 0, reason: '$source');
        expect(input.drift, isFalse, reason: '$source');
      }
    });
  });

  group('KeyboardInputSource', () {
    testWidgets('reads pressed keys and releases', (tester) async {
      final source = KeyboardInputSource();
      expect(source.read().throttle, 0);

      await simulateKeyDownEvent(LogicalKeyboardKey.arrowUp);
      expect(source.read().throttle, 1);

      await simulateKeyDownEvent(LogicalKeyboardKey.keyA);
      expect(source.read().steering, -1);

      await simulateKeyDownEvent(LogicalKeyboardKey.space);
      expect(source.read().drift, isTrue);

      await simulateKeyUpEvent(LogicalKeyboardKey.arrowUp);
      expect(source.read().throttle, 0);

      // Leave no key pressed for the next test.
      await simulateKeyUpEvent(LogicalKeyboardKey.keyA);
      await simulateKeyUpEvent(LogicalKeyboardKey.space);
      expect(source.read().steering, 0);
      expect(source.read().drift, isFalse);
    });
  });

  group('TouchControls', () {
    testWidgets('buttons drive the source while held', (tester) async {
      final source = TouchInputSource();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: TouchControls(source: source)),
        ),
      );

      final throttle = find.text('Go');
      expect(throttle, findsOneWidget);

      final go = await tester.startGesture(tester.getCenter(throttle));
      expect(source.read().throttle, 1);
      await go.up();
      expect(source.read().throttle, 0);

      // Releasing far outside the button still clears the flag.
      final brake = find.text('Brake');
      final braking = await tester.startGesture(tester.getCenter(brake));
      expect(source.read().brake, 1);
      await braking.moveBy(const Offset(0, -300));
      await braking.up();
      expect(source.read().brake, 0);
    });
  });
}
