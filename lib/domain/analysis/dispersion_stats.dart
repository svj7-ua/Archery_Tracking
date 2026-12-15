/// Estadísticas de agrupación por tanda, equipo y sesión.
library;

import 'dart:math' as math;

import '../session_models.dart';
import 'geometry.dart';
import 'samples.dart';

/// Análisis de una tanda: métricas brutas y, solo en Entrenamiento, ajustadas
/// por atípicos. En Competición y Selección de flechas `adjusted == raw`
/// (nunca se excluye nada).
class SampleAnalysis {
  SampleAnalysis._(this.sample, this.points, this.flags, this.outliers);

  final RoundSample sample;

  /// Todos los impactos con posición (cm), nunca se modifican.
  final List<Pt> points;

  /// true = excluido en las métricas ajustadas.
  final List<bool> flags;
  final OutlierResult? outliers;

  factory SampleAnalysis.of(RoundSample s) {
    final pts = s.points;
    final out = s.mode == ShootingMode.training ? detectOutliers(pts) : null;
    return SampleAnalysis._(
      s,
      pts,
      out?.flags ?? List<bool>.filled(pts.length, false),
      out,
    );
  }

  List<Pt> get keptPoints => [
    for (var i = 0; i < points.length; i++)
      if (!flags[i]) points[i],
  ];

  int get excluded => flags.where((f) => f).length;
  GroupMetrics? get raw => GroupMetrics.of(points);
  GroupMetrics? get adjusted => GroupMetrics.of(keptPoints);

  /// Puntos en mrad (para comparar entre distancias).
  List<Pt> mrad(List<Pt> pts) => [
    for (final p in pts)
      Pt(cmToMrad(p.x, sample.distanceM), cmToMrad(p.y, sample.distanceM)),
  ];
}

/// Resumen de dispersión de un conjunto de tandas, bruto frente a ajustado.
class DispersionSummary {
  DispersionSummary(
    this.raw,
    this.adjusted,
    this.shots,
    this.excluded,
    this.trainingShots,
  );

  final PooledDispersion raw;
  final PooledDispersion adjusted;
  final int shots;
  final int excluded;

  /// Impactos de tandas de entrenamiento (los únicos a los que se aplica la
  /// exclusión de atípicos).
  final int trainingShots;

  double get excludedPct =>
      trainingShots == 0 ? 0 : 100 * excluded / trainingShots;
}

DispersionSummary summarizeDispersion(List<RoundSample> samples) {
  final raw = PooledDispersion(), adj = PooledDispersion();
  var shots = 0, excluded = 0, training = 0;
  for (final s in samples) {
    final a = SampleAnalysis.of(s);
    if (a.points.isEmpty) continue;
    shots += a.points.length;
    raw.add(a.mrad(a.points));
    adj.add(a.mrad(a.keptPoints));
    if (s.mode == ShootingMode.training) {
      training += a.points.length;
      excluded += a.excluded;
    }
  }
  return DispersionSummary(raw, adj, shots, excluded, training);
}

/// Dispersión de una configuración de equipo.
class ConfigStats {
  ConfigStats({
    required this.key,
    required this.label,
    required this.shots,
    required this.sessions,
    required this.groups,
    required this.sigmaMrad,
    required this.interval,
    required this.meanRadiusMrad,
    required this.distances,
    required this.excluded,
  });

  final String key;
  final String label;
  final int shots;
  final int sessions;
  final int groups;

  /// σ radial en mrad (null si no hay grupos con ≥ 2 impactos).
  final double? sigmaMrad;
  final (double, double)? interval;
  final double meanRadiusMrad;
  final Set<int> distances;
  final int excluded;

  static const minShots = 20;
  static const minSessions = 2;

  bool get sufficient =>
      sigmaMrad != null && shots >= minShots && sessions >= minSessions;

  /// σ en cm a [distanceM].
  double? sigmaCmAt(int distanceM) =>
      sigmaMrad == null ? null : mradToCm(sigmaMrad!, distanceM);
}

/// ¿Difieren de forma clara dos configuraciones? Solo si ambas tienen datos
/// suficientes y sus intervalos del 80 % no se solapan.
bool clearlyDifferent(ConfigStats a, ConfigStats b) {
  if (!a.sufficient || !b.sufficient) return false;
  final x = a.interval!, y = b.interval!;
  return x.$2 < y.$1 || y.$2 < x.$1;
}

typedef ProfileRef = ({String id, int rev, String name});

List<ConfigStats> compareBows(
  List<RoundSample> samples, {
  bool adjusted = true,
}) => _compare(samples, (s) {
  final p = s.bowProfile;
  return p == null ? null : (id: p.id, rev: p.rev, name: p.name);
}, adjusted);

List<ConfigStats> compareArrows(
  List<RoundSample> samples, {
  bool adjusted = true,
}) => _compare(samples, (s) {
  final p = s.arrowProfile;
  return p == null ? null : (id: p.id, rev: p.rev, name: p.name);
}, adjusted);

List<ConfigStats> _compare(
  List<RoundSample> samples,
  ProfileRef? Function(RoundSample) refOf,
  bool adjusted,
) {
  final byKey = <String, List<RoundSample>>{};
  final refs = <String, ProfileRef>{};
  for (final s in samples) {
    final r = refOf(s);
    if (r == null) continue;
    final k = '${r.id}#${r.rev}';
    byKey.putIfAbsent(k, () => []).add(s);
    refs[k] = r;
  }
  // Se añade «rN» al nombre solo si el mismo perfil tiene varias revisiones.
  final revsPerId = <String, int>{};
  for (final r in refs.values) {
    revsPerId[r.id] = (revsPerId[r.id] ?? 0) + 1;
  }
  final out = <ConfigStats>[];
  for (final e in byKey.entries) {
    final pool = PooledDispersion();
    final sessions = <String>{};
    final distances = <int>{};
    var excluded = 0, sumR = 0.0, nR = 0;
    for (final s in e.value) {
      final a = SampleAnalysis.of(s);
      final pts = adjusted ? a.keptPoints : a.points;
      if (pts.isEmpty) continue;
      if (pts.length >= 2) sessions.add(s.sessionId);
      distances.add(s.distanceM);
      excluded += adjusted ? a.excluded : 0;
      final m = a.mrad(pts);
      pool.add(m);
      final g = GroupMetrics.of(m);
      if (g != null && g.n >= 2) {
        sumR += g.meanRadius * g.n;
        nR += g.n;
      }
    }
    final r = refs[e.key]!;
    out.add(
      ConfigStats(
        key: e.key,
        label: revsPerId[r.id]! > 1 ? '${r.name} (r${r.rev})' : r.name,
        shots: pool.shots,
        sessions: sessions.length,
        groups: pool.groups,
        sigmaMrad: pool.sigma,
        interval: pool.interval80,
        meanRadiusMrad: nR == 0 ? 0 : sumR / nR,
        distances: distances,
        excluded: excluded,
      ),
    );
  }
  out.sort((a, b) {
    if (a.sufficient != b.sufficient) return a.sufficient ? -1 : 1;
    final sa = a.sigmaMrad ?? double.infinity,
        sb = b.sigmaMrad ?? double.infinity;
    return sa.compareTo(sb);
  });
  return out;
}

/// Dispersión de cada sesión (σ en mrad) en orden cronológico: consistencia
/// de la agrupación a lo largo del tiempo.
class DispersionPoint {
  const DispersionPoint(this.date, this.sessionId, this.sigmaMrad, this.shots);
  final DateTime date;
  final String sessionId;
  final double sigmaMrad;
  final int shots;
}

List<DispersionPoint> dispersionSeries(
  List<RoundSample> samples, {
  bool adjusted = true,
}) {
  final bySession = <String, List<RoundSample>>{};
  for (final s in samples) {
    bySession.putIfAbsent(s.sessionId, () => []).add(s);
  }
  final out = <DispersionPoint>[];
  for (final e in bySession.values) {
    final pool = PooledDispersion();
    for (final s in e) {
      final a = SampleAnalysis.of(s);
      pool.add(a.mrad(adjusted ? a.keptPoints : a.points));
    }
    final sg = pool.sigma;
    if (sg != null) {
      out.add(DispersionPoint(e.first.date, e.first.sessionId, sg, pool.shots));
    }
  }
  out.sort((a, b) => a.date.compareTo(b.date));
  return out;
}

/// Desviación típica de la serie de σ por sesión (menor = más consistente).
/// Null con menos de 3 sesiones.
double? consistencyOf(List<DispersionPoint> series) {
  if (series.length < 3) return null;
  final m = mean(series.map((p) => p.sigmaMrad));
  var s = 0.0;
  for (final p in series) {
    s += (p.sigmaMrad - m) * (p.sigmaMrad - m);
  }
  return s == 0 ? 0 : math.sqrt(s / (series.length - 1));
}
