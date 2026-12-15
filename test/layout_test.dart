import 'package:archery_tracking/data/database.dart';
import 'package:archery_tracking/data/session_repository.dart';
import 'package:archery_tracking/domain/session_models.dart';
import 'package:archery_tracking/domain/target_faces.dart';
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

/// Un móvil pequeño (360x640 dp) no debe desbordar en modo posición, ni con
/// diana triple (selector de spot extra) ni al colocar la marca.
void main() {
  for (final face in [wa122, wa40Triple]) {
    testWidgets(
      'modo posición sin desbordes en 360x640 (${face.name})',
      timeout: const Timeout(Duration(seconds: 60)),
      (tester) async {
        tester.view.physicalSize = const Size(360, 640);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final db = AppDatabase(NativeDatabase.memory());
        final session = ArcherySession(
          id: 'lay1',
          date: DateTime(2026, 12, 11),
          bow: BowType.recurve,
          rounds: [
            SessionRound(
              RoundSpec(face: face, distanceM: 18, ends: 10, arrowsPerEnd: 3),
            ),
          ],
        );
        await tester.runAsync(() => SessionRepository(db).save(session));
        await tester.pumpWidget(
          ProviderScope(
            overrides: [databaseProvider.overrideWithValue(db)],
            child: testApp(const ScoringScreen(sessionId: 'lay1')),
          ),
        );
        await settle(tester);
        await tester.tap(find.text('Posición'));
        await settle(tester);

        // Colocar la marca (aparece la fila de resultado y los chips).
        final face0 = find.byType(ClipRRect).last;
        await tester.tapAt(tester.getCenter(face0));
        await settle(tester);
        expect(find.text('Confirmar'), findsOneWidget);
        expect(tester.takeException(), isNull);

        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(milliseconds: 10));
      },
    );
  }
}
