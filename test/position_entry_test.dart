import 'package:archery_tracking/data/database.dart';
import 'package:archery_tracking/data/session_repository.dart';
import 'package:archery_tracking/domain/session_models.dart';
import 'package:archery_tracking/domain/target_faces.dart';
import 'package:archery_tracking/features/scoring/position_entry.dart';
import 'package:archery_tracking/features/scoring/scoring_screen.dart';
import 'package:archery_tracking/providers.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_app.dart';

import 'package:material_ui/material_ui.dart';

Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 3; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 80)),
    );
    await tester.pump(const Duration(milliseconds: 350));
  }
}

void main() {
  testWidgets(
    'anotar por posición: tocar el centro da X con posición y se confirma',
    timeout: const Timeout(Duration(seconds: 60)),
    (tester) async {
      tester.view.physicalSize = const Size(800, 2000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final db = AppDatabase(NativeDatabase.memory());
      final session = ArcherySession(
        id: 'pos1',
        date: DateTime(2026, 12, 11),
        bow: BowType.recurve,
        rounds: const [
          SessionRound(
            RoundSpec(face: wa122, distanceM: 70, ends: 2, arrowsPerEnd: 3),
          ),
        ],
      );
      await tester.runAsync(() => SessionRepository(db).save(session));

      await tester.pumpWidget(
        ProviderScope(
          overrides: [databaseProvider.overrideWithValue(db)],
          child: testApp(const ScoringScreen(sessionId: 'pos1')),
        ),
      );
      await settle(tester);

      await tester.tap(find.text('Posición'));
      await settle(tester);
      expect(find.byType(PositionEntry), findsOneWidget);
      expect(find.textContaining('Toca la diana'), findsOneWidget);

      final face = find.descendant(
        of: find.byType(PositionEntry),
        matching: find.byType(ClipRRect),
      );
      await tester.tapAt(tester.getCenter(face.first));
      await settle(tester);
      expect(find.text('Confirmar'), findsOneWidget);
      expect(find.text('Calculado'), findsOneWidget);

      await tester.tap(find.text('Confirmar'));
      await settle(tester);

      final saved = await tester.runAsync(
        () => SessionRepository(db).byId('pos1'),
      );
      final arrow = saved!.arrows.single;
      expect(arrow.isX, true);
      expect(arrow.hasPosition, true);
      expect(arrow.distanceCm!, lessThan(1.0));

      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(milliseconds: 10));
    },
  );
}
