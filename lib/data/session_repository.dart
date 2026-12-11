import 'dart:convert';

import 'package:drift/drift.dart';

import '../domain/session_models.dart';
import '../domain/session_validation.dart';
import 'database.dart';

/// Resultado de importar una copia de seguridad.
class ImportResult {
  const ImportResult({
    required this.imported,
    required this.updated,
    required this.keptLocal,
    required this.skipped,
  });

  /// Sesiones nuevas.
  final int imported;

  /// Sesiones locales sustituidas por la copia (la copia tenía más flechas).
  final int updated;

  /// Sesiones que ya existían y se conservaron porque tenían igual o más
  /// flechas que la copia.
  final int keptLocal;

  /// Sesiones inválidas, descartadas.
  final int skipped;
}

class SessionRepository {
  SessionRepository(this._db);

  final AppDatabase _db;

  static const backupFormat = 'archery_tracking_backup';
  static const backupVersion = 1;
  static const maxImportChars = 5000000;
  static const maxImportSessions = 5000;

  Future<void> save(ArcherySession s) =>
      _db.into(_db.sessions).insertOnConflictUpdate(_companion(s));

  SessionsCompanion _companion(ArcherySession s) => SessionsCompanion.insert(
    id: s.id,
    date: s.date,
    completed: Value(s.isComplete),
    json: jsonEncode(s.toJson()),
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

  /// Copia de seguridad de todas las sesiones en JSON compacto.
  Future<String> exportJson() async {
    final sessions = await all();
    return jsonEncode({
      'format': backupFormat,
      'version': backupVersion,
      'exportedAt': DateTime.now().toIso8601String(),
      'sessions': [for (final s in sessions) s.toJson()],
    });
  }

  /// Importa una copia (o una sola sesión) en una única transacción.
  ///
  /// - Se validan las sesiones; las inválidas se descartan.
  /// - Si una sesión ya existe se conserva la que tenga más flechas: restaurar
  ///   una copia antigua nunca machaca datos locales más avanzados.
  ///
  /// Lanza [FormatException] si el texto no es válido o es demasiado grande.
  Future<ImportResult> importJson(String text) async {
    if (text.length > maxImportChars) {
      throw const FormatException('La copia es demasiado grande');
    }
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
      final v = data['version'];
      if (v is! int || v > backupVersion) {
        throw const FormatException(
          'La copia es de una versión más nueva de la app',
        );
      }
      items = data['sessions'] as List;
    } else if (data is Map<String, dynamic> && data.containsKey('rounds')) {
      items = [data];
    } else {
      throw const FormatException('No es una copia de Archery Tracking');
    }
    if (items.length > maxImportSessions) {
      throw const FormatException('La copia tiene demasiadas sesiones');
    }

    var imported = 0, updated = 0, kept = 0, skipped = 0;
    await _db.transaction(() async {
      for (final item in items) {
        final ArcherySession incoming;
        try {
          incoming = ArcherySession.fromJson(item as Map<String, dynamic>);
          validateSession(incoming);
        } catch (_) {
          skipped++;
          continue;
        }
        final existing = await byId(incoming.id);
        if (existing == null) {
          await save(incoming);
          imported++;
        } else if (incoming.arrowCount > existing.arrowCount) {
          await save(incoming);
          updated++;
        } else {
          kept++;
        }
      }
    });
    return ImportResult(
      imported: imported,
      updated: updated,
      keptLocal: kept,
      skipped: skipped,
    );
  }
}
