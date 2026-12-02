import 'package:flutter/services.dart';
import 'package:kart_racer_core/kart_racer_core.dart';

import 'input_source.dart';

/// Keyboard input for desktop (APP.md M3 task 2).
///
/// Polls [HardwareKeyboard.logicalKeysPressed], which the framework
/// already maintains for every key event the window receives. Nothing
/// to register, nothing to remove.
///
/// - Arrow keys or WASD: throttle, brake, steering. Brake held at a
///   stop is the reverse gear (the mapping lives in core's `step`).
/// - Space: drift (held)
class KeyboardInputSource implements InputSource {
  @override
  VehicleInput read() {
    final pressed = HardwareKeyboard.instance.logicalKeysPressed;
    bool isPressed(LogicalKeyboardKey key) => pressed.contains(key);

    final up =
        isPressed(LogicalKeyboardKey.arrowUp) ||
        isPressed(LogicalKeyboardKey.keyW);
    final down =
        isPressed(LogicalKeyboardKey.arrowDown) ||
        isPressed(LogicalKeyboardKey.keyS);
    final left =
        isPressed(LogicalKeyboardKey.arrowLeft) ||
        isPressed(LogicalKeyboardKey.keyA);
    final right =
        isPressed(LogicalKeyboardKey.arrowRight) ||
        isPressed(LogicalKeyboardKey.keyD);

    return VehicleInput(
      throttle: up ? 1.0 : 0.0,
      brake: down ? 1.0 : 0.0,
      steering: (right ? 1.0 : 0.0) + (left ? -1.0 : 0.0),
      drift: isPressed(LogicalKeyboardKey.space),
    );
  }
}
