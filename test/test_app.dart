import 'package:archery_tracking/l10n/l10n.dart';
import 'package:archery_tracking/ui/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Locale fijo de los tests de widgets: los buscadores usan textos en español.
const testLocale = Locale('es');

/// MaterialApp con el tema y las traducciones de la app, en español.
Widget testApp(Widget home, {Brightness brightness = Brightness.light}) =>
    MaterialApp(
      locale: testLocale,
      supportedLocales: supportedLocales,
      localizationsDelegates: localizationsDelegates,
      theme: buildAppTheme(brightness),
      home: home,
    );
