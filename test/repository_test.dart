import 'dart:convert';

import 'package:archery_tracking/data/database.dart';
import 'package:archery_tracking/data/session_repository.dart';
import 'package:archery_tracking/domain/scoring.dart';
import 'package:archery_tracking/domain/session_models.dart';
import 'package:archery_tracking/domain/target_faces.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

ArcherySession make(String id, {DateTime? date, int arrows = 0}) {
  var s = ArcherySession(
    id: id,
    date: date ?? DateTime(2026, 12, 11),
    bow: BowType.recurve,
    name: 'Sesión $id',
    rounds: const [
      SessionRound(
        RoundSpec(face: wa122, distanceM: 70, ends: 2, arrowsPerEnd: 3),
      ),
    ],
  );
  for (var i = 0; i < arrows; i++) {
    s = s.withArrow(scoreArrow(wa122, i.toDouble(), 0));
  }
  return s;
}

void main() {
  late AppDatabase db;
  late SessionRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = SessionRepository(db);
  });
  tearDown(() => db.close());

  test('guardar, leer y actualizar una sesión conserva las flechas', () async {
    await repo.save(make('a', arrows: 2));
    var s = (await repo.byId('a'))!;
    expect(s.arrowCount, 2);
    expect(s.isComplete, false);
    expect(s.arrows.first.hasPosition, true);

    s = s.withArrow(const Arrow(9));
    await repo.save(s);
    expect((await repo.byId('a'))!.arrowCount, 3);
    expect((await repo.all()).length, 1);
  });

  test('la sesión completada se marca y se ordena por fecha descendente', () async {
    await repo.save(make('viejo', date: DateTime(2026, 1, 1), arrows: 6));
    await repo.save(make('nuevo', date: DateTime(2026, 6, 1)));
    final all = await repo.all();
    expect(all.map((s) => s.id), ['nuevo', 'viejo']);
    final rows = await db.select(db.sessions).get();
    expect(rows.firstWhere((r) => r.id == 'viejo').completed, true);
    expect(rows.firstWhere((r) => r.id == 'nuevo').completed, false);
  });

  test('borrar elimina la sesión', () async {
    await repo.save(make('a'));
    await repo.delete('a');
    expect(await repo.byId('a'), isNull);
  });

  test('una fila corrupta se omite sin impedir cargar las demás', () async {
    await repo.save(make('ok', arrows: 1));
    await db.into(db.sessions).insert(
      SessionsCompanion.insert(
        id: 'roto',
        date: DateTime(2026, 12, 12),
        json: '{"id":"roto"}',
        completed: const Value(false),
      ),
    );
    final all = await repo.all();
    expect(all.map((s) => s.id), ['ok']);
  });

  test('exportar e importar en otra base reproduce las sesiones', () async {
    await repo.save(make('a', arrows: 6));
    await repo.save(make('b', arrows: 2));
    final json = await repo.exportJson();

    final db2 = AppDatabase(NativeDatabase.memory());
    addTearDown(db2.close);
    final repo2 = SessionRepository(db2);
    final r = await repo2.importJson(json);
    expect(r.imported, 2);
    expect(r.skipped, 0);
    expect((await repo2.byId('a'))!.total, (await repo.byId('a'))!.total);

    // Importar de nuevo no duplica (mismo id).
    await repo2.importJson(json);
    expect((await repo2.all()).length, 2);
  });

  test('importar texto inválido lanza FormatException', () async {
    expect(() => repo.importJson('no es json'), throwsFormatException);
    expect(() => repo.importJson('{"foo":1}'), throwsFormatException);
    expect(
      () => repo.importJson('{"format":"otra","sessions":[]}'),
      throwsFormatException,
    );
  });

  test('importar cuenta como omitidas las sesiones inválidas', () async {
    final good = make('g', arrows: 1).toJson();
    final text =
        '{"format":"archery_tracking_backup","version":1,"sessions":[${jsonEncode(good)},{"id":"x"}]}';
    final r = await repo.importJson(text);
    expect((r.imported, r.skipped), (1, 1));
  });
}
