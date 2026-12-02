import 'package:kart_racer_core/kart_racer_core.dart';
import 'package:material_ui/material_ui.dart';

import 'input_source.dart';

/// Touch input source for mobile (APP.md M3 task 2).
///
/// Plain flags: the hold-buttons in [TouchControls] set them on press
/// and clear them on release. The simulation reads them through
/// [read], exactly like the keyboard source.
class TouchInputSource implements InputSource {
  bool _throttle = false;
  bool _brake = false;
  bool _steerLeft = false;
  bool _steerRight = false;
  bool _drift = false;

  void setThrottle(bool held) => _throttle = held;

  void setBrake(bool held) => _brake = held;

  void setSteerLeft(bool held) => _steerLeft = held;

  void setSteerRight(bool held) => _steerRight = held;

  void setDrift(bool held) => _drift = held;

  @override
  VehicleInput read() => VehicleInput(
    throttle: _throttle ? 1.0 : 0.0,
    brake: _brake ? 1.0 : 0.0,
    // Both sides pressed cancel out, same as the keyboard source.
    steering: (_steerRight ? 1.0 : 0.0) + (_steerLeft ? -1.0 : 0.0),
    drift: _drift,
  );
}

/// On-screen hold-buttons for mobile. The game screen places this
/// widget (usually over the 3D view); each button drives [source]
/// while the finger is held down.
class TouchControls extends StatelessWidget {
  const TouchControls({super.key, required this.source});

  final TouchInputSource source;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Row(
              children: [
                _HoldButton(label: '\u2190', onHeld: source.setSteerLeft),
                const SizedBox(width: 12),
                _HoldButton(label: '\u2192', onHeld: source.setSteerRight),
              ],
            ),
            Row(
              children: [
                _HoldButton(label: 'Drift', onHeld: source.setDrift),
                const SizedBox(width: 12),
                _HoldButton(label: 'Brake', onHeld: source.setBrake),
                const SizedBox(width: 12),
                _HoldButton(label: 'Go', onHeld: source.setThrottle),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// One circular hold-button. [Listener] (not a gesture detector)
/// tracks the pointer from down to up, so releasing anywhere — even
/// outside the button — still reports the release.
class _HoldButton extends StatelessWidget {
  const _HoldButton({required this.label, required this.onHeld});

  final String label;
  final void Function(bool held) onHeld;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Listener(
      onPointerDown: (_) => onHeld(true),
      onPointerUp: (_) => onHeld(false),
      onPointerCancel: (_) => onHeld(false),
      child: Container(
        width: 72,
        height: 72,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: scheme.primary.withValues(alpha: 0.7),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: scheme.onPrimary,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
