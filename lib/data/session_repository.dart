import 'dart:convert';

import 'package:drift/drift.dart';

import '../domain/equipment.dart';
import '../domain/session_models.dart';
import '../domain/session_validation.dart';
import 'database.dart';

/// Motivo por el que se rechaza una copia; la UI lo traduce.
enum BackupError {
  tooLarge,
  invalidJson,
  notABackup,
  newerVersion,
  tooManySessions,
}

/// Copia rechazada. Sigue siendo una [FormatException] para quien la capture
/// de forma genérica; [code] permite mostrar el mensaje en el idioma activo.
class BackupFormatException extends FormatException {
  const BackupFormatException(this.code) : super('Invalid backup');
  final BackupError code;
}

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
  static const backupVersion = 2;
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
    final row = await (_db.select(
      _db.sessions,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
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

  // ── Perfiles de equipo ────────────────────────────────────────────────

  Future<void> saveBow(BowProfile p) => _db
      .into(_db.bowProfiles)
      .insertOnConflictUpdate(
        BowProfilesCompanion.insert(id: p.id, json: jsonEncode(p.toJson())),
      );

  Future<void> deleteBow(String id) =>
      (_db.delete(_db.bowProfiles)..where((t) => t.id.equals(id))).go();

  Future<void> saveArrow(ArrowProfile p) => _db
      .into(_db.arrowProfiles)
      .insertOnConflictUpdate(
        ArrowProfilesCompanion.insert(id: p.id, json: jsonEncode(p.toJson())),
      );

  Future<void> deleteArrow(String id) =>
      (_db.delete(_db.arrowProfiles)..where((t) => t.id.equals(id))).go();

  Stream<List<BowProfile>> watchBows() => _db
      .select(_db.bowProfiles)
      .watch()
      .map((rows) => _sorted([for (final r in rows) ?_decodeBow(r.json)]));

  Stream<List<ArrowProfile>> watchArrows() => _db
      .select(_db.arrowProfiles)
      .watch()
      .map((rows) => _sorted([for (final r in rows) ?_decodeArrow(r.json)]));

  Future<List<BowProfile>> allBows() async => _sorted([
    for (final r in await _db.select(_db.bowProfiles).get())
      ?_decodeBow(r.json),
  ]);

  Future<List<ArrowProfile>> allArrows() async => _sorted([
    for (final r in await _db.select(_db.arrowProfiles).get())
      ?_decodeArrow(r.json),
  ]);

  List<T> _sorted<T>(List<T> l) {
    String name(T p) => p is BowProfile ? p.name : (p as ArrowProfile).name;
    return l
      ..sort((a, b) => name(a).toLowerCase().compareTo(name(b).toLowerCase()));
  }

  BowProfile? _decodeBow(String raw) {
    try {
      return BowProfile.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  ArrowProfile? _decodeArrow(String raw) {
    try {
      return ArrowProfile.fromJson(jsonDecode(raw) as Map<String, dynamic>);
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
      'bowProfiles': [for (final p in await allBows()) p.toJson()],
      'arrowProfiles': [for (final p in await allArrows()) p.toJson()],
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
      throw const BackupFormatException(BackupError.tooLarge);
    }
    final Object? data;
    try {
      data = jsonDecode(text);
    } on FormatException {
      throw const BackupFormatException(BackupError.invalidJson);
    }
    final List items;
    List bowItems = const [], arrowItems = const [];
    if (data is Map<String, dynamic> && data['sessions'] is List) {
      if (data['format'] != backupFormat) {
        throw const BackupFormatException(BackupError.notABackup);
      }
      final v = data['version'];
      if (v is! int || v > backupVersion) {
        throw const BackupFormatException(BackupError.newerVersion);
      }
      items = data['sessions'] as List;
      if (data['bowProfiles'] is List) bowItems = data['bowProfiles'] as List;
      if (data['arrowProfiles'] is List) {
        arrowItems = data['arrowProfiles'] as List;
      }
    } else if (data is Map<String, dynamic> && data.containsKey('rounds')) {
      items = [data];
    } else {
      throw const BackupFormatException(BackupError.notABackup);
    }
    if (items.length > maxImportSessions) {
      throw const BackupFormatException(BackupError.tooManySessions);
    }

    var imported = 0, updated = 0, kept = 0, skipped = 0;
    await _db.transaction(() async {
      // Perfiles: se conserva la revisión más reciente de cada uno.
      final bows = {for (final b in await allBows()) b.id: b};
      for (final item in bowItems.take(maxImportSessions)) {
        try {
          final p = BowProfile.fromJson(item as Map<String, dynamic>);
          if ((bows[p.id]?.rev ?? 0) < p.rev && p.name.length <= 100) {
            await saveBow(p);
          }
        } catch (_) {}
      }
      final arrows = {for (final a in await allArrows()) a.id: a};
      for (final item in arrowItems.take(maxImportSessions)) {
        try {
          final p = ArrowProfile.fromJson(item as Map<String, dynamic>);
          if ((arrows[p.id]?.rev ?? 0) < p.rev &&
              p.name.length <= 100 &&
              p.count >= 1 &&
              p.count <= 99) {
            await saveArrow(p);
          }
        } catch (_) {}
      }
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
