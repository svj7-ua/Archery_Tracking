import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'data/database.dart';
import 'data/session_repository.dart';
import 'domain/analysis/samples.dart';
import 'domain/equipment.dart';
import 'domain/scoring.dart';
import 'domain/session_models.dart';

final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase.open();
  ref.onDispose(db.close);
  return db;
});

final repositoryProvider = Provider<SessionRepository>(
  (ref) => SessionRepository(ref.watch(databaseProvider)),
);

/// Todas las sesiones guardadas, de la más reciente a la más antigua. Se
/// libera al salir de las pantallas que la usan (cada flecha anotada no debe
/// volver a decodificar todo el historial).
final sessionsProvider = StreamProvider.autoDispose<List<ArcherySession>>(
  (ref) => ref.watch(repositoryProvider).watchAll(),
);

/// Último error de guardado, para avisar al usuario (la flecha se ve en
/// pantalla pero no llegó a la base de datos).
class SaveErrorNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void report(String message) => state = message;
  void clear() => state = null;
}

final saveErrorProvider = NotifierProvider<SaveErrorNotifier, String?>(
  SaveErrorNotifier.new,
);

/// Sesión que se está anotando. Cada cambio se guarda en el momento y los
/// guardados se encadenan (se ejecutan en orden), así que si la app se cierra
/// se puede retomar donde se quedó.
class ActiveSessionNotifier extends Notifier<ArcherySession?> {
  Future<void> _pending = Future.value();
  String? _requestedId;

  @override
  ArcherySession? build() => null;

  SessionRepository get _repo => ref.read(repositoryProvider);

  /// Carga una sesión. Si mientras tanto se pidió otra, se descarta el
  /// resultado obsoleto.
  Future<void> load(String id) async {
    _requestedId = id;
    state = null;
    // Primero se terminan los guardados en curso: si no, se podría leer una
    // versión antigua y la siguiente flecha la guardaría encima.
    await _pending;
    final s = await _repo.byId(id);
    if (_requestedId != id) return;
    state = s;
  }

  void clear() {
    _requestedId = null;
    state = null;
  }

  /// Espera a que terminen los guardados pendientes.
  Future<void> flush() => _pending;

  void _persist(ArcherySession s) {
    _pending = _pending.then((_) => _repo.save(s)).catchError((Object _) {
      ref
          .read(saveErrorProvider.notifier)
          .report('No se pudo guardar la última flecha. Reintenta.');
    });
  }

  Future<void> addArrow(Arrow arrow) async {
    final s = state;
    if (s == null || s.isComplete) return;
    final next = s.withArrow(arrow);
    state = next;
    _persist(next);
  }

  Future<void> undo() async {
    final s = state;
    if (s == null || s.arrowCount == 0) return;
    final next = s.withoutLastArrow();
    state = next;
    _persist(next);
  }
}

final activeSessionProvider =
    NotifierProvider<ActiveSessionNotifier, ArcherySession?>(
      ActiveSessionNotifier.new,
    );

/// Perfiles de arco y de flechas guardados (orden alfabético).
final bowProfilesProvider = StreamProvider.autoDispose<List<BowProfile>>(
  (ref) => ref.watch(repositoryProvider).watchBows(),
);

final arrowProfilesProvider = StreamProvider.autoDispose<List<ArrowProfile>>(
  (ref) => ref.watch(repositoryProvider).watchArrows(),
);

/// Filtros activos de la pantalla de estadísticas (se conservan al navegar).
class StatsFilterNotifier extends Notifier<StatsFilter> {
  @override
  StatsFilter build() => StatsFilter.none;

  void set(StatsFilter f) => state = f;
  void reset() => state = StatsFilter.none;
}

final statsFilterProvider = NotifierProvider<StatsFilterNotifier, StatsFilter>(
  StatsFilterNotifier.new,
);
