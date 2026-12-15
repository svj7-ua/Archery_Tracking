import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'database.g.dart';

/// Una fila por sesión. El contenido completo va como JSON (`json`) para que
/// añadir campos al modelo no obligue a migrar la base de datos; `date` y
/// `completed` son columnas aparte para ordenar y filtrar sin deserializar.
class Sessions extends Table {
  TextColumn get id => text()();
  DateTimeColumn get date => dateTime()();
  BoolColumn get completed => boolean().withDefault(const Constant(false))();
  TextColumn get json => text()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Perfiles de arco (última revisión de cada uno; las sesiones guardan su
/// propia instantánea). El contenido va como JSON, igual que las sesiones.
@DataClassName('BowRow')
class BowProfiles extends Table {
  TextColumn get id => text()();
  TextColumn get json => text()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Perfiles de flechas (ver [BowProfiles]).
@DataClassName('ArrowRow')
class ArrowProfiles extends Table {
  TextColumn get id => text()();
  TextColumn get json => text()();

  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(tables: [Sessions, BowProfiles, ArrowProfiles])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  /// Base de datos en el dispositivo (SQLite): móvil y escritorio.
  AppDatabase.open() : super(driftDatabase(name: 'archery_tracking'));

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, from, to) async {
      // v1 -> v2: perfiles de equipo. La tabla de sesiones no cambia.
      if (from < 2) {
        await m.createTable(bowProfiles);
        await m.createTable(arrowProfiles);
      }
    },
  );
}
