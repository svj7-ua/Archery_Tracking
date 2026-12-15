import 'dart:math' as math;

import 'package:archery_tracking/data/database.dart';
import 'package:archery_tracking/data/session_repository.dart';
import 'package:archery_tracking/domain/analysis/samples.dart';
import 'package:archery_tracking/domain/equipment.dart';
import 'package:archery_tracking/domain/scoring.dart';
import 'package:archery_tracking/domain/session_models.dart';
import 'package:archery_tracking/domain/target_faces.dart';
import 'package:archery_tracking/features/equipment/equipment_screen.dart';
import 'package:archery_tracking/features/history/progress_screen.dart';
import 'package:archery_tracking/features/history/session_detail_screen.dart';
import 'package:archery_tracking/features/scoring/scoring_screen.dart';
import 'package:archery_tracking/providers.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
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

Future<void> close(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(milliseconds: 10));
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 50)),
  );
}

ArcherySession filled(
  String id,
  ShootingMode mode,
  int shots, {
  DateTime? date,
  BowProfile? bow,
  ArrowProfile? arrow,
  int arrowsPerEnd = 6,
}) {
  final rnd = math.Random(id.hashCode);
  final ends = (shots / arrowsPerEnd).ceil();
  var s = ArcherySession(
    id: id,
    date: date ?? DateTime(2026, 12, 1),
    bow: BowType.recurve,
    mode: mode,
    bowProfile: bow,
    arrowProfile: arrow,
    rounds: [
      SessionRound(
        RoundSpec(
          face: wa40,
          distanceM: 18,
          ends: ends,
          arrowsPerEnd: arrowsPerEnd,
        ),
      ),
    ],
  );
  for (var i = 0; i < shots; i++) {
    final x = (rnd.nextDouble() - 0.5) * 6, y = (rnd.nextDouble() - 0.5) * 6;
    s = s.withArrow(
      scoreArrow(
        wa40,
        x,
        y,
        n: mode == ShootingMode.arrowSelection ? i % 8 + 1 : null,
      ),
    );
  }
  return s;
}

Widget app(AppDatabase db, Widget home) => ProviderScope(
  overrides: [databaseProvider.overrideWithValue(db)],
  child: testApp(home),
);

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  const arrows = ArrowProfile(id: 'f', name: 'Flechas X', count: 8);
  const bowA = BowProfile(id: 'a', name: 'Arco A', braceHeightCm: 21.5);

  testWidgets('entrenamiento: registra impactos sin puntuar ni pedir valor', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final db = AppDatabase(NativeDatabase.memory());
    final s = filled('tr1', ShootingMode.training, 0, bow: bowA);
    await tester.runAsync(() => SessionRepository(db).save(s));
    await tester.pumpWidget(app(db, const ScoringScreen(sessionId: 'tr1')));
    await settle(tester);

    // Sin selector Numérica/Posición ni teclado de puntuación.
    expect(find.text('Numérica'), findsNothing);
    expect(find.textContaining('impactos'), findsWidgets);
    await tester.tapAt(tester.getCenter(find.byType(ClipRRect).last));
    await settle(tester);
    expect(find.text('Confirmar impacto'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('Confirmar impacto'));
    await settle(tester);
    final saved = await tester.runAsync(
      () => SessionRepository(db).byId('tr1'),
    );
    expect(saved!.arrowCount, 1);
    expect(saved.arrows.single.hasPosition, isTrue);
    expect(saved.bowProfile!.name, 'Arco A');
    await close(tester);
  });

  testWidgets('selección de flechas: pide número y avanza a la siguiente', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final db = AppDatabase(NativeDatabase.memory());
    final s = filled('as1', ShootingMode.arrowSelection, 0, arrow: arrows);
    await tester.runAsync(() => SessionRepository(db).save(s));
    await tester.pumpWidget(app(db, const ScoringScreen(sessionId: 'as1')));
    await settle(tester);

    await tester.tapAt(tester.getCenter(find.byType(ClipRRect).last));
    await settle(tester);
    // Sin número elegido no se puede confirmar.
    expect(find.text('Elige el número de la flecha'), findsNothing);
    expect(find.text('Confirmar impacto'), findsOneWidget);
    final btn = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Confirmar impacto'),
    );
    expect(btn.onPressed, isNull);

    await tester.tap(find.widgetWithText(ChoiceChip, '3'));
    await settle(tester);
    expect(find.text('Confirmar flecha 3'), findsOneWidget);
    await tester.tap(find.text('Confirmar flecha 3'));
    await settle(tester);
    final saved = await tester.runAsync(
      () => SessionRepository(db).byId('as1'),
    );
    expect(saved!.arrows.single.n, 3);
    expect(find.widgetWithText(ChoiceChip, '3 · 1'), findsOneWidget);
    // La puntuación oculta no se filtra: ni total de tirada ni acumulado.
    expect(find.text('10'), findsNothing);
    expect(find.text('X'), findsNothing);
    expect(tester.takeException(), isNull);
    await close(tester);
  });

  testWidgets('estadísticas: pestañas, filtros activos y restablecer', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final db = AppDatabase(NativeDatabase.memory());
    final repo = SessionRepository(db);
    final all = [
      for (var i = 0; i < 3; i++)
        filled(
          't$i',
          ShootingMode.training,
          24,
          date: DateTime(2026, 12, 1 + i),
          bow: bowA,
          arrow: arrows,
        ),
      for (var i = 0; i < 2; i++)
        filled(
          'c$i',
          ShootingMode.competition,
          12,
          date: DateTime(2026, 12, 5 + i),
        ),
      for (var i = 0; i < 2; i++)
        filled(
          'a$i',
          ShootingMode.arrowSelection,
          48,
          date: DateTime(2026, 12, 8 + i),
          arrow: arrows,
        ),
    ];
    await tester.runAsync(() async {
      for (final s in all) {
        await repo.save(s);
      }
    });
    final container = ProviderContainer(
      overrides: [databaseProvider.overrideWithValue(db)],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: testApp(const ProgressScreen()),
      ),
    );
    await settle(tester);
    expect(find.textContaining('Sin filtros · 7 sesiones'), findsOneWidget);
    expect(find.textContaining('Dispersión σ'), findsWidgets);

    for (final tab in ['Equipo', 'Entrenamiento', 'Competición', 'General']) {
      await tester.tap(find.text(tab));
      await settle(tester);
      expect(tester.takeException(), isNull, reason: tab);
    }

    // Filtro por modo: solo entrenamiento (3 de 7).
    container
        .read(statsFilterProvider.notifier)
        .set(const StatsFilter(modes: {ShootingMode.training}));
    await settle(tester);
    expect(find.textContaining('3 de 7 sesiones'), findsOneWidget);
    await tester.tap(find.text('Restablecer'));
    await settle(tester);
    expect(find.textContaining('Sin filtros'), findsOneWidget);
    await close(tester);
  });

  testWidgets('equipo: crear arco, editar parámetros crea revisión', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final db = AppDatabase(NativeDatabase.memory());
    await tester.pumpWidget(app(db, const EquipmentScreen()));
    await settle(tester);

    await tester.tap(find.text('Nuevo arco'));
    await settle(tester);
    await tester.enterText(find.widgetWithText(TextField, 'Nombre'), 'Arco B');
    await tester.enterText(
      find.widgetWithText(TextField, 'Fuerza de las palas (lb)'),
      '38',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Fistmele (cm)'),
      '22,5',
    );
    await tester.tap(find.text('Guardar'));
    await settle(tester);
    expect(find.text('Arco B'), findsOneWidget);
    expect(find.textContaining('38 lb · 22,5 cm'), findsOneWidget);

    await tester.tap(find.text('Arco B'));
    await settle(tester);
    await tester.enterText(
      find.widgetWithText(TextField, 'Fistmele (cm)'),
      '23',
    );
    await tester.tap(find.text('Guardar'));
    await settle(tester);
    final bows = await tester.runAsync(() => SessionRepository(db).allBows());
    expect(bows!.single.rev, 2);
    expect(bows.single.braceHeightCm, 23);
    await close(tester);
  });

  testWidgets('detalle de entrenamiento y de selección renderiza sin errores', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final db = AppDatabase(NativeDatabase.memory());
    final repo = SessionRepository(db);
    await tester.runAsync(() async {
      await repo.save(filled('t', ShootingMode.training, 30, arrow: arrows));
      await repo.save(
        filled('a', ShootingMode.arrowSelection, 48, arrow: arrows),
      );
    });
    for (final id in ['t', 'a']) {
      await tester.pumpWidget(app(db, SessionDetailScreen(sessionId: id)));
      await settle(tester);
      expect(tester.takeException(), isNull, reason: id);
      expect(find.textContaining('impactos registrados'), findsOneWidget);
    }
    expect(find.text('Ranking de flechas'), findsOneWidget);
    await close(tester);
  });
}
