import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

/// Preferencias de interfaz del dispositivo (no van en la copia de
/// seguridad). Ver ADR-002.
@immutable
class AppPreferences {
  const AppPreferences({this.themeMode = ThemeMode.system, this.language});

  final ThemeMode themeMode;

  /// Código de idioma ('es', 'en') o null para seguir al sistema.
  final String? language;

  Locale? get locale => language == null ? null : Locale(language!);

  AppPreferences copyWith({
    ThemeMode? themeMode,
    String? Function()? language,
  }) => AppPreferences(
    themeMode: themeMode ?? this.themeMode,
    language: language == null ? this.language : language(),
  );

  Map<String, dynamic> toJson() => {
    'theme': themeMode.name,
    if (language != null) 'language': language,
  };

  static const supportedLanguages = ['en', 'es'];

  factory AppPreferences.fromJson(Map<String, dynamic> j) {
    final theme = ThemeMode.values.where((m) => m.name == j['theme']);
    final lang = j['language'];
    return AppPreferences(
      themeMode: theme.isEmpty ? ThemeMode.system : theme.first,
      language: lang is String && supportedLanguages.contains(lang)
          ? lang
          : null,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is AppPreferences &&
      other.themeMode == themeMode &&
      other.language == language;

  @override
  int get hashCode => Object.hash(themeMode, language);
}

abstract class PreferencesStore {
  Future<AppPreferences> load();
  Future<void> save(AppPreferences prefs);
}

/// En memoria: tests y valor por defecto si no hay almacenamiento.
class MemoryPreferencesStore implements PreferencesStore {
  MemoryPreferencesStore([this._value = const AppPreferences()]);
  AppPreferences _value;

  @override
  Future<AppPreferences> load() async => _value;

  @override
  Future<void> save(AppPreferences prefs) async => _value = prefs;
}

/// `preferences.json` en el directorio de soporte de la app. Un archivo
/// dañado o ausente vuelve a los valores por defecto.
class FilePreferencesStore implements PreferencesStore {
  FilePreferencesStore([this._dir]);
  Directory? _dir;
  Future<void> _pending = Future.value();

  Future<File> _file() async {
    _dir ??= await getApplicationSupportDirectory();
    return File('${_dir!.path}${Platform.pathSeparator}preferences.json');
  }

  @override
  Future<AppPreferences> load() async {
    try {
      final f = await _file();
      if (!await f.exists()) return const AppPreferences();
      final data = jsonDecode(await f.readAsString());
      if (data is Map<String, dynamic>) return AppPreferences.fromJson(data);
    } catch (_) {
      // Preferencias ilegibles: se usan las de por defecto.
    }
    return const AppPreferences();
  }

  @override
  Future<void> save(AppPreferences prefs) {
    // Encadenado: dos cambios rápidos no se escriben desordenados.
    _pending = _pending.then((_) async {
      try {
        final f = await _file();
        await f.parent.create(recursive: true);
        // Escritura atómica: si la app muere a medias queda el archivo
        // anterior, no uno truncado.
        final tmp = File('${f.path}.tmp');
        await tmp.writeAsString(jsonEncode(prefs.toJson()), flush: true);
        await tmp.rename(f.path);
      } catch (_) {
        // No guardar una preferencia no debe romper la app.
      }
    });
    return _pending;
  }
}

/// Almacén y valor inicial; `main()` los sustituye por los reales.
final preferencesStoreProvider = Provider<PreferencesStore>(
  (ref) => MemoryPreferencesStore(),
);
final initialPreferencesProvider = Provider<AppPreferences>(
  (ref) => const AppPreferences(),
);

class PreferencesNotifier extends Notifier<AppPreferences> {
  @override
  AppPreferences build() => ref.read(initialPreferencesProvider);

  void _set(AppPreferences next) {
    if (next == state) return;
    state = next;
    ref.read(preferencesStoreProvider).save(next);
  }

  void setThemeMode(ThemeMode mode) => _set(state.copyWith(themeMode: mode));

  /// null = idioma del sistema.
  void setLanguage(String? code) => _set(state.copyWith(language: () => code));
}

final preferencesProvider =
    NotifierProvider<PreferencesNotifier, AppPreferences>(
      PreferencesNotifier.new,
    );
