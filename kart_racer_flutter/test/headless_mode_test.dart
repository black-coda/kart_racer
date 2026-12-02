import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kart_racer/game/rendering/kart_scene_view.dart';
import 'package:kart_racer/screens/drive_sandbox_screen.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets(
    'the renderer can be disabled while the simulation keeps running',
    (
      tester,
    ) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(home: DriveSandboxScreen()),
        ),
      );
      expect(find.byType(KartSceneView), findsOneWidget);

      // H drops the renderer out of the tree; the label names the mode.
      await tester.sendKeyDownEvent(LogicalKeyboardKey.keyH);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.keyH);
      await tester.pump();
      expect(find.byType(KartSceneView), findsNothing);
      expect(
        find.text('Renderer off — simulation still running (H)'),
        findsOneWidget,
      );

      // The fixed-step loop under the missing renderer keeps stepping:
      // half a second of frames must move the race timer off 0:00.0.
      expect(find.text('0:00.0'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump();
      expect(find.text('0:00.0'), findsNothing);

      // H brings the renderer back.
      await tester.sendKeyDownEvent(LogicalKeyboardKey.keyH);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.keyH);
      await tester.pump();
      expect(find.byType(KartSceneView), findsOneWidget);
    },
  );
}
