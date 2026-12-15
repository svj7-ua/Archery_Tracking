/// Estadísticas de puntuación. Solo usan tandas de **Competición**: el
/// entrenamiento y la selección de flechas nunca entran aquí, y la
/// exclusión de atípicos nunca se aplica a las puntuaciones.
library;

import '../scoring.dart';
import '../session_models.dart';
import '../stats.dart';
import 'samples.dart';

class SessionScore {
  const SessionScore({
    required this.sessionId,
    required this.date,
    required this.total,
    required this.arrows,
    required this.average,
    required this.complete,
  });

  final String sessionId;
  final DateTime date;

  /// Suma de las tandas que cumplen el filtro.
  final int total;
  final int arrows;
  final double average;

  /// Todas las tandas incluidas están terminadas (si no, el total es parcial
  /// y no es comparable).
  final bool complete;
}

class CompetitionSummary {
  const CompetitionSummary({
    required this.sessions,
    required this.arrowCount,
    required this.averagePerArrow,
    required this.averagePerEnd,
    required this.bestTotal,
    required this.averageTotal,
  });

  /// Cronológico, de la más antigua a la más reciente.
  final List<SessionScore> sessions;
  final int arrowCount;
  final double averagePerArrow;

  /// Media del total de una tirada (suma de sus flechas).
  final double averagePerEnd;
  final int? bestTotal;
  final double? averageTotal;
}

CompetitionSummary summarizeCompetition(List<RoundSample> samples) {
  final comp = [
    for (final s in samples)
      if (s.mode == ShootingMode.competition) s,
  ];
  final bySession = <String, List<RoundSample>>{};
  for (final s in comp) {
    bySession.putIfAbsent(s.sessionId, () => []).add(s);
  }
  final scores = <SessionScore>[];
  for (final list in bySession.values) {
    final arrows = <Arrow>[for (final s in list) ...s.round.arrows];
    final st = computeStats(arrows);
    scores.add(
      SessionScore(
        sessionId: list.first.sessionId,
        date: list.first.date,
        total: st.total,
        arrows: st.count,
        average: st.average,
        complete: _allRoundsDone(list),
      ),
    );
  }
  scores.sort((a, b) => a.date.compareTo(b.date));
  final all = <Arrow>[for (final s in comp) ...s.round.arrows];
  final st = computeStats(all);
  final endTotals = [
    for (final s in comp)
      for (final e in s.round.ends)
        if (e.arrows.length == s.round.spec.arrowsPerEnd) e.total,
  ];
  final done = [
    for (final s in scores)
      if (s.complete) s.total,
  ];
  return CompetitionSummary(
    sessions: scores,
    arrowCount: st.count,
    averagePerArrow: st.average,
    averagePerEnd: endTotals.isEmpty
        ? 0
        : endTotals.fold(0, (a, b) => a + b) / endTotals.length,
    bestTotal: done.isEmpty ? null : done.reduce((a, b) => a > b ? a : b),
    averageTotal: done.isEmpty
        ? null
        : done.fold(0, (a, b) => a + b) / done.length,
  );
}

/// ¿Están terminadas todas las tandas de la sesión que encajan con las
/// incluidas (misma distancia y diana)? Las tandas sin empezar no aparecen en
/// las muestras, pero cuentan para decidir si el total es completo.
bool _allRoundsDone(List<RoundSample> list) {
  final keys = {for (final s in list) '${s.distanceM}/${s.faceId}'};
  return list.first.session.rounds
      .where((r) => keys.contains('${r.spec.distanceM}/${r.spec.face.id}'))
      .every((r) => r.isComplete);
}
