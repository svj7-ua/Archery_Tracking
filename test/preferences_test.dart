import 'dart:io';

import 'package:archery_tracking/app.dart';
import 'package:archery_tracking/data/database.dart';
import 'package:archery_tracking/providers.dart';
import 'package:archery_tracking/settings/preferences.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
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
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  group('AppPreferences', () {
    test('JSON ida y vuelta', () {
      const p = AppPreferences(themeMode: ThemeMode.dark, language: 'es');
      expect(AppPreferences.fromJson(p.toJson()), p);
      expect(
        AppPreferences.fromJson(const AppPreferences().toJson()),
        const AppPreferences(),
      );
    });

    test('valores desconocidos vuelven a los de por defecto', () {
      final p = AppPreferences.fromJson({'theme': 'neon', 'language': 'fr'});
      expect(p.themeMode, ThemeMode.system);
      expect(p.language, isNull);
      expect(p.locale, isNull);
    });

    test('el archivo persiste entre instancias y tolera basura', () async {
      final dir = await Directory.systemTemp.createTemp('prefs_test');
      addTearDown(() => dir.delete(recursive: true));
      final a = FilePreferencesStore(dir);
      expect(await a.load(), const AppPreferences());
      await a.save(
        const AppPreferences(themeMode: ThemeMode.light, language: 'en'),
      );
      final b = FilePreferencesStore(dir);
      expect(
        await b.load(),
        const AppPreferences(themeMode: ThemeMode.light, language: 'en'),
      );
      File('${dir.path}${Platform.pathSeparator}preferences.json')
          .writeAsStringSync('{no json');
      expect(await FilePreferencesStore(dir).load(), const AppPreferences());
    });
  });

  testWidgets(
    'Ajustes: tema e idioma cambian al momento y se guardan',
    timeout: const Timeout(Duration(seconds: 60)),
    (tester) async {
      tester.view.physicalSize = const Size(420, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final db = AppDatabase(NativeDatabase.memory());
      final store = MemoryPreferencesStore();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
            preferencesStoreProvider.overrideWithValue(store),
            initialPreferencesProvider.overrideWithValue(
              const AppPreferences(language: 'es'),
            ),
          ],
          child: const ArcheryApp(),
        ),
      );
      await settle(tester);

      // Marca y navegación inferior en móvil.
      expect(find.text('Archery Tracker'), findsWidgets);
      expect(find.byType(NavigationBar), findsOneWidget);

      await tester.tap(find.text('Ajustes'));
      await settle(tester);

      Brightness brightness() =>
          Theme.of(tester.element(find.text('Apariencia'))).brightness;

      await tester.tap(find.text('Oscuro'));
      await settle(tester);
      expect(brightness(), Brightness.dark);
      expect((await store.load()).themeMode, ThemeMode.dark);

      await tester.tap(find.text('Claro'));
      await settle(tester);
      expect(brightness(), Brightness.light);

      await tester.tap(find.text('English'));
      await settle(tester);
      expect(find.text('Appearance'), findsOneWidget);
      expect(find.text('Home'), findsOneWidget);
      expect((await store.load()).language, 'en');

      await tester.tap(find.text('Español'));
      await settle(tester);
      expect(find.text('Apariencia'), findsOneWidget);

      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(milliseconds: 10));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
    },
  );

  testWidgets(
    'Inglés: secciones traducidas y atrás en una pestaña vuelve a Inicio',
    timeout: const Timeout(Duration(seconds: 60)),
    (tester) async {
      tester.view.physicalSize = const Size(420, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final db = AppDatabase(NativeDatabase.memory());
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
            initialPreferencesProvider.overrideWithValue(
              const AppPreferences(language: 'en'),
            ),
          ],
          child: const ArcheryApp(),
        ),
      );
      await settle(tester);
      expect(find.text('No sessions yet'), findsOneWidget);
      expect(find.text('New session'), findsOneWidget);

      await tester.tap(find.text('Statistics'));
      await settle(tester);
      expect(find.text('Training'), findsWidgets);
      expect(find.text('Competition'), findsWidgets);
      // Pestaña raíz: sin flecha atrás.
      expect(find.byType(BackButton), findsNothing);

      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('Equipment'),
        ),
      );
      await settle(tester);
      expect(find.text('Bows'), findsOneWidget);
      expect(find.text('New bow'), findsOneWidget);

      // Atrás del sistema en una pestaña: vuelve a Inicio, no cierra la app.
      await tester.binding.handlePopRoute();
      await settle(tester);
      expect(find.text('No sessions yet'), findsOneWidget);

      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(milliseconds: 10));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
    },
  );

  testWidgets(
    'Pantalla ancha: riel lateral en lugar de barra inferior',
    timeout: const Timeout(Duration(seconds: 60)),
    (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final db = AppDatabase(NativeDatabase.memory());
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
            initialPreferencesProvider.overrideWithValue(
              const AppPreferences(language: 'en'),
            ),
          ],
          child: const ArcheryApp(),
        ),
      );
      await settle(tester);
      expect(find.byType(NavigationRail), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);
      expect(find.text('No sessions yet'), findsOneWidget);

      await tester.tap(find.text('Statistics'));
      await settle(tester);
      expect(find.byType(NavigationRail), findsOneWidget);

      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(milliseconds: 10));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
    },
  );
}
