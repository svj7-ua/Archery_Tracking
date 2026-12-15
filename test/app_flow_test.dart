import 'package:archery_tracking/app.dart';
import 'package:archery_tracking/data/database.dart';
import 'package:archery_tracking/providers.dart';
import 'package:archery_tracking/settings/preferences.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Espera a que la base de datos (async real) responda y deja avanzar la UI.
/// No usa pumpAndSettle: los indicadores de carga animados nunca se asientan.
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
    'crear sesión, anotar flechas, deshacer y ver en inicio',
    timeout: const Timeout(Duration(seconds: 60)),
    (tester) async {
      tester.view.physicalSize = const Size(800, 1800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final db = AppDatabase(NativeDatabase.memory());

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
            initialPreferencesProvider.overrideWithValue(
              const AppPreferences(language: 'es'),
            ),
          ],
          child: const ArcheryApp(),
        ),
      );
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pump();
      expect(find.textContaining('Todavía no hay sesiones'), findsOneWidget);

      // Nueva sesión con la configuración por defecto (1 tanda 6x6, 70 m).
      await tester.tap(find.text('Nuevo tiro'));
      await settle(tester);
      expect(find.text('Nuevo tiro conteado'), findsOneWidget);
      await tester.tap(find.text('Empezar'));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 200)),
      );
      await settle(tester);

      // Pantalla de anotación: teclado con X, 10..1 y M.
      expect(find.text('M'), findsWidgets);
      await tester.tap(find.widgetWithText(FilledButton, '9'));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();
      await tester.tap(find.widgetWithText(FilledButton, 'X'));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();
      expect(find.text('19'), findsWidgets); // 9 + X(10)
      expect(find.textContaining('2/36 flechas'), findsOneWidget);

      await tester.tap(find.byTooltip('Deshacer última flecha'));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();
      expect(find.textContaining('1/36 flechas'), findsOneWidget);

      // Volver al inicio: la sesión aparece "En curso" y se puede retomar.
      // El atrás del sistema (Android) vuelve al inicio, no cierra la app.
      await tester.binding.handlePopRoute();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await settle(tester);
      expect(find.text('En curso'), findsOneWidget);
      expect(find.textContaining('1/36 flechas'), findsOneWidget);

      // Cierre ordenado: primero el árbol (cancela los streams), luego la base.
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(milliseconds: 10));
      // No se cierra la base en memoria: su cierre espera a streams de drift y
      // bloquea el test; el proceso de test la descarta al terminar.
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
    },
  );
}
