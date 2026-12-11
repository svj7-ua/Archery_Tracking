import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'data/database.dart';
import 'data/session_repository.dart';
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

/// Todas las sesiones guardadas, de la más reciente a la más antigua.
final sessionsProvider = StreamProvider<List<ArcherySession>>(
  (ref) => ref.watch(repositoryProvider).watchAll(),
);

/// Sesión que se está anotando. Cada flecha se guarda en el momento, así que
/// si la app se cierra se puede retomar donde se quedó.
class ActiveSessionNotifier extends Notifier<ArcherySession?> {
  @override
  ArcherySession? build() => null;

  SessionRepository get _repo => ref.read(repositoryProvider);

  Future<void> load(String id) async {
    state = await _repo.byId(id);
  }

  void clear() => state = null;

  Future<void> addArrow(Arrow arrow) async {
    final s = state;
    if (s == null || s.isComplete) return;
    final next = s.withArrow(arrow);
    state = next;
    await _repo.save(next);
  }

  Future<void> undo() async {
    final s = state;
    if (s == null || s.arrowCount == 0) return;
    final next = s.withoutLastArrow();
    state = next;
    await _repo.save(next);
  }
}

final activeSessionProvider =
    NotifierProvider<ActiveSessionNotifier, ArcherySession?>(
      ActiveSessionNotifier.new,
    );
