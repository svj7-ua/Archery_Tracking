import 'package:archery_tracking/features/elimination/elimination_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<void> pickMiss(WidgetTester tester, int times) async {
  for (var i = 0; i < times; i++) {
    await tester.tap(find.widgetWithText(FilledButton, 'M'));
    await tester.pump();
  }
}

void main() {
  setUp(() {});

  testWidgets('sets: si fallas todo, el rival gana en 3 sets y hay revancha', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(home: EliminationScreen()));

    expect(find.textContaining('Puntuación del rival'), findsOneWidget);
    await tester.tap(find.text('Olímpico'));
    await tester.pump();
    expect(find.textContaining('28 – 30'), findsOneWidget);
    await tester.tap(find.text('Empezar'));
    await tester.pumpAndSettle();

    await pickMiss(tester, 9); // 3 sets de 3 flechas: el rival suma 6 puntos
    await tester.pumpAndSettle();
    expect(find.text('Ha ganado el rival'), findsOneWidget);
    expect(find.text('Set 3'), findsOneWidget);
    expect(find.text('Set 4'), findsNothing);

    await tester.tap(find.text('Revancha'));
    await tester.pumpAndSettle();
    expect(find.text('Ha ganado el rival'), findsNothing);
    expect(find.text('Set 1'), findsNothing);
  });

  testWidgets('acumulada: 5 tiradas y gana el mayor total', (tester) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(home: EliminationScreen()));

    await tester.tap(find.text('Acumulada'));
    await tester.pump();
    await tester.tap(find.text('Empezar'));
    await tester.pumpAndSettle();

    await pickMiss(tester, 14);
    expect(find.text('Ha ganado el rival'), findsNothing);
    await pickMiss(tester, 1);
    await tester.pumpAndSettle();
    expect(find.text('Ha ganado el rival'), findsOneWidget);
    expect(find.text('Tirada 5'), findsOneWidget);
  });

  testWidgets('deshacer quita la última flecha de la tirada en curso', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(home: EliminationScreen()));
    await tester.tap(find.text('Empezar'));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FilledButton, '9'));
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, '8'));
    await tester.pump();
    expect(find.text('17'), findsOneWidget);
    await tester.tap(find.text('Deshacer'));
    await tester.pump();
    expect(find.text('9'), findsWidgets);
    expect(find.text('17'), findsNothing);
  });
}
