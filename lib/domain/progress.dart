import 'scoring.dart';
import 'session_models.dart';
import 'stats.dart';
import 'target_faces.dart';

/// Un punto de la gráfica de progreso.
class ProgressPoint {
  const ProgressPoint({
    required this.date,
    required this.average,
    required this.total,
    required this.arrowCount,
    required this.sessionId,
  });

  final DateTime date;

  /// Media por flecha de las tandas que cumplen el filtro.
  final double average;
  final int total;
  final int arrowCount;
  final String sessionId;
}

/// Distancias (m) presentes en las sesiones, de mayor a menor.
List<int> distancesIn(Iterable<ArcherySession> sessions) {
  final set = {
    for (final s in sessions)
      for (final r in s.rounds) r.spec.distanceM,
  };
  return set.toList()..sort((a, b) => b.compareTo(a));
}

/// Dianas presentes en las sesiones, en el orden del catálogo.
List<TargetFace> facesIn(Iterable<ArcherySession> sessions) {
  final ids = {
    for (final s in sessions)
      for (final r in s.rounds) r.spec.face.id,
  };
  return [
    for (final f in allFaces)
      if (ids.contains(f.id)) f,
  ];
}

/// Serie temporal (de la más antigua a la más reciente) para comparar
/// sesiones. Solo cuentan las flechas de las tandas que cumplan los filtros
/// de distancia ([distanceM]), diana ([faceId]) y arco ([bow]); cada filtro
/// null no restringe. Con [onlyComplete] se omiten las sesiones sin terminar
/// (una sesión de 3 flechas no debe pesar como un punto más). Las sesiones
/// sin flechas que cumplan el filtro se omiten.
List<ProgressPoint> progressSeries(
  Iterable<ArcherySession> sessions, {
  int? distanceM,
  String? faceId,
  BowType? bow,
  bool onlyComplete = false,
}) {
  final points = <ProgressPoint>[];
  for (final s in sessions) {
    if (bow != null && s.bow != bow) continue;
    if (onlyComplete && !s.isComplete) continue;
    final arrows = <Arrow>[
      for (final r in s.rounds)
        if ((distanceM == null || r.spec.distanceM == distanceM) &&
            (faceId == null || r.spec.face.id == faceId))
          ...r.arrows,
    ];
    if (arrows.isEmpty) continue;
    final st = computeStats(arrows);
    points.add(
      ProgressPoint(
        date: s.date,
        average: st.average,
        total: st.total,
        arrowCount: st.count,
        sessionId: s.id,
      ),
    );
  }
  points.sort((a, b) => a.date.compareTo(b.date));
  return points;
}
