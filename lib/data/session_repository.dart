import 'dart:convert';

import 'package:drift/drift.dart';

import '../domain/session_models.dart';
import 'database.dart';

/// Resultado de importar una copia de seguridad.
class ImportResult {
  const ImportResult({required this.imported, required this.skipped});
  final int imported;
  final int skipped;
}

class SessionRepository {
  SessionRepository(this._db);

  final AppDatabase _db;

  static const backupFormat = 'archery_tracking_backup';
  static const backupVersion = 1;

  Future<void> save(ArcherySession s) =>
      _db.into(_db.sessions).insertOnConflictUpdate(
        SessionsCompanion.insert(
          id: s.id,
          date: s.date,
          completed: Value(s.isComplete),
          json: jsonEncode(s.toJson()),
        ),
      );

  Future<void> delete(String id) =>
      (_db.delete(_db.sessions)..where((t) => t.id.equals(id))).go();

  Future<ArcherySession?> byId(String id) async {
    final row = await (_db.select(_db.sessions)
          ..where((t) => t.id.equals(id)))
        .getSingleOrNull();
    return row == null ? null : _decode(row.json);
  }

  Stream<List<ArcherySession>> watchAll() {
    final q = _db.select(_db.sessions)
      ..orderBy([(t) => OrderingTerm.desc(t.date)]);
    return q.watch().map(_decodeAll);
  }

  Future<List<ArcherySession>> all() async {
    final q = _db.select(_db.sessions)
      ..orderBy([(t) => OrderingTerm.desc(t.date)]);
    return _decodeAll(await q.get());
  }

  /// Una sesión corrupta se omite sin impedir cargar las demás.
  List<ArcherySession> _decodeAll(List<Session> rows) => [
    for (final r in rows) ?_decode(r.json),
  ];

  ArcherySession? _decode(String raw) {
    try {
      return ArcherySession.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  /// Copia de seguridad de todas las sesiones en JSON.
  Future<String> exportJson() async {
    final sessions = await all();
    return const JsonEncoder.withIndent('  ').convert({
      'format': backupFormat,
      'version': backupVersion,
      'exportedAt': DateTime.now().toIso8601String(),
      'sessions': [for (final s in sessions) s.toJson()],
    });
  }

  /// Importa una copia (o una sola sesión). Las sesiones con el mismo id se
  /// sobrescriben. Lanza [FormatException] si el texto no es válido.
  Future<ImportResult> importJson(String text) async {
    final Object? data;
    try {
      data = jsonDecode(text);
    } on FormatException {
      throw const FormatException('El texto no es un JSON válido');
    }
    final List items;
    if (data is Map<String, dynamic> && data['sessions'] is List) {
      if (data['format'] != backupFormat) {
        throw const FormatException('No es una copia de Archery Tracking');
      }
      items = data['sessions'] as List;
    } else if (data is Map<String, dynamic> && data.containsKey('rounds')) {
      items = [data];
    } else {
      throw const FormatException('No es una copia de Archery Tracking');
    }
    var ok = 0, bad = 0;
    for (final item in items) {
      try {
        await save(ArcherySession.fromJson(item as Map<String, dynamic>));
        ok++;
      } catch (_) {
        bad++;
      }
    }
    return ImportResult(imported: ok, skipped: bad);
  }
}
