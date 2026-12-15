import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'settings/preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Las preferencias se leen antes del primer fotograma: así la app arranca
  // ya con el tema y el idioma elegidos, sin parpadeo.
  final store = FilePreferencesStore();
  final prefs = await store.load();
  runApp(
    ProviderScope(
      overrides: [
        preferencesStoreProvider.overrideWithValue(store),
        initialPreferencesProvider.overrideWithValue(prefs),
      ],
      child: const ArcheryApp(),
    ),
  );
}
