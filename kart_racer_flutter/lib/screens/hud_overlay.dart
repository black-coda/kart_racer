import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../game/simulation_host/hud_providers.dart';

/// Speed, lap, position and timer drawn over the 3D view (APP.md M3
/// task 6).
///
/// Watches [hudProvider] only: the host feeds the provider, the
/// overlay reads it, neither reaches across. [IgnorePointer] keeps the
/// overlay from stealing taps from the touch controls under it.
class HudOverlay extends ConsumerWidget {
  const HudOverlay({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hud = ref.watch(hudProvider);
    return IgnorePointer(
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _chip(context, Text('Lap ${hud.lap + 1}')),
                  _chip(context, Text(formatRaceTime(hud.raceSeconds))),
                  _chip(context, Text('P ${hud.position}/${hud.racers}')),
                ],
              ),
              const SizedBox(height: 8),
              // Centered under the top row: never in the way of the
              // touch controls at the bottom corners.
              Center(
                child: _chip(
                  context,
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        '${hud.speedKph.round()}',
                        style: TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'km/h',
                        style: TextStyle(
                          fontSize: 15,
                          color: Colors.white.withValues(alpha: 0.8),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Dark translucent backing so the text stays readable over any
  /// part of the 3D scene.
  Widget _chip(BuildContext context, Widget child) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    decoration: BoxDecoration(
      color: Colors.black.withValues(alpha: 0.55),
      borderRadius: BorderRadius.circular(8),
    ),
    child: DefaultTextStyle.merge(
      style: const TextStyle(color: Colors.white, fontSize: 18),
      child: child,
    ),
  );
}
