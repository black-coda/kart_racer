import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kart_racer/game/simulation_host/hud_providers.dart';
import 'package:kart_racer/screens/hud_overlay.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('formatRaceTime', () {
    test('formats minutes, seconds and tenths', () {
      expect(formatRaceTime(0), '0:00.0');
      expect(formatRaceTime(5.3), '0:05.3');
      expect(formatRaceTime(75.2), '1:15.2');
      expect(formatRaceTime(600), '10:00.0');
    });

    test('rounds to tenths before splitting, never prints 0:60.0', () {
      expect(formatRaceTime(59.96), '1:00.0');
      expect(formatRaceTime(-3), '0:00.0');
    });
  });

  group('hudProvider', () {
    test('starts neutral and a feed replaces the snapshot', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      expect(container.read(hudProvider).lap, 0);
      expect(container.read(hudProvider).position, 1);
      expect(container.read(hudProvider).racers, 1);

      container
          .read(hudProvider.notifier)
          .feed(const HudData(lap: 2, speedKph: 71.6, raceSeconds: 75.2));

      final hud = container.read(hudProvider);
      expect(hud.lap, 2);
      expect(hud.speedKph, 71.6);
      expect(hud.raceSeconds, 75.2);
    });
  });

  testWidgets('overlay shows the fed snapshot, then the next one', (
    tester,
  ) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: Scaffold(body: HudOverlay())),
      ),
    );

    // Neutral defaults: the driver is on lap 1 before any gate.
    expect(find.text('Lap 1'), findsOneWidget);
    expect(find.text('0:00.0'), findsOneWidget);
    expect(find.text('P 1/1'), findsOneWidget);
    expect(find.text('0'), findsOneWidget);
    expect(find.text('km/h'), findsOneWidget);

    // The host feeds after a fixed step; the overlay follows.
    container
        .read(hudProvider.notifier)
        .feed(
          const HudData(
            speedKph: 71.6,
            lap: 2,
            position: 3,
            racers: 5,
            raceSeconds: 75.2,
          ),
        );
    await tester.pump();

    expect(find.text('Lap 3'), findsOneWidget);
    expect(find.text('1:15.2'), findsOneWidget);
    expect(find.text('P 3/5'), findsOneWidget);
    expect(find.text('72'), findsOneWidget);
    expect(find.text('km/h'), findsOneWidget);
  });
}
