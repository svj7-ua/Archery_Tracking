import 'dart:io';

import 'package:archery_tracking/data/database.dart';
import 'package:archery_tracking/features/elimination/elimination_screen.dart';
import 'package:archery_tracking/features/session_setup/setup_screen.dart';
import 'package:archery_tracking/l10n/l10n.dart';
import 'package:archery_tracking/providers.dart';
import 'package:archery_tracking/ui/theme/app_theme.dart';
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Las etiquetas en inglés son más largas: en un móvil estrecho no deben
/// partirse en dos líneas («Competiti-on», «Oppon-ent»).
Widget _app(Widget home) => MaterialApp(
  locale: const Locale('en'),
  supportedLocales: supportedLocales,
  localizationsDelegates: localizationsDelegates,
  theme: buildAppTheme(Brightness.light),
  home: home,
);

void _phone(WidgetTester tester) {
  tester.view.physicalSize = const Size(360, 780);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

/// La fuente de los tests dibuja cada letra como un cuadrado, mucho más ancha
/// que la real: con Roboto (incluida en el SDK) se mide como en el móvil.
Future<void> _loadRoboto() async {
  final dir =
      '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts';
  final loader = FontLoader('Roboto');
  for (final weight in ['regular', 'medium', 'bold']) {
    final bytes = File('$dir/roboto-$weight.ttf').readAsBytesSync();
    loader.addFont(Future.value(ByteData.sublistView(bytes)));
  }
  await loader.load();
}

void main() {
  setUpAll(_loadRoboto);

  testWidgets('selector de modo: etiquetas en una línea a 360 dp', (
    tester,
  ) async {
    _phone(tester);
    final db = AppDatabase(NativeDatabase.memory());
    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: _app(const SetupScreen()),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));

    final reference = tester.getSize(find.text('Arrows')).height;
    expect(tester.getSize(find.text('Competition')).height, reference);
    expect(tester.getSize(find.text('Training')).height, reference);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 10));
  });

  testWidgets('eliminatoria: «Opponent» en una línea a 360 dp', (tester) async {
    _phone(tester);
    await tester.pumpWidget(_app(const EliminationScreen()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start'));
    await tester.pumpAndSettle();
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.text('9').last);
      await tester.pumpAndSettle();
    }

    final opponent = find.text('Opponent');
    expect(opponent, findsOneWidget);
    expect(
      tester.getSize(opponent).height,
      tester.getSize(find.text('You').last).height,
    );
    expect(tester.takeException(), isNull);
  });
}
