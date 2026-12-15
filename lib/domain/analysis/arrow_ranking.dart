/// Ranking de flechas individuales de un perfil (Top 6 clasificación, Top 3
/// eliminatorias). Metodología en `.claude/docs/design/001-feature-expansion.md`.
///
/// 1. Solo cuentan las tandas de sesiones «selección de flechas» cuyo perfil
///    de flechas es la configuración elegida (`id#rev`).
/// 2. Los impactos se pasan a mrad (comparables entre distancias).
/// 3. Se resta el desplazamiento de puntería de cada tanda (centroide de
///    TODAS las flechas de esa tanda): lo que queda es lo que distingue a una
///    flecha de las demás, no cuánto apuntó el arquero ese día.
/// 4. Para cada flecha: centroide propio, σ = sqrt(Σd² / (2(n−1))).
/// 5. Contracción hacia la σ del perfil (bayes empírico) para no premiar
///    muestras pequeñas con suerte:
///    σ²_c = (ν·σ² + ν0·σ²_perfil) / (ν + ν0), ν = n − 1, ν0 = 4.
/// 6. Elegible: ≥ [minShots] impactos. «Fiable» además: ≥ 2 sesiones.
///    El ranking ordena por σ_c ascendente entre las elegibles.
library;

import 'dart:math' as math;

import '../session_models.dart';
import '../target_faces.dart';
import 'geometry.dart';
import 'samples.dart';

const rankMinShots = 6;
const rankPriorDf = 4.0;

/// Una tanda con menos impactos numerados no se usa: al centrarla en su propio
/// centroide aportaría puntos artificialmente perfectos.
const rankMinRoundShots = 4;

class ArrowRank {
  ArrowRank({
    required this.number,
    required this.shots,
    required this.sessions,
    required this.sigmaMrad,
    required this.shrunkMrad,
    required this.meanRadiusMrad,
    required this.offsetMrad,
    required this.betweenSessionsMrad,
    required this.points,
  });

  final int number;
  final int shots;
  final int sessions;

  /// σ sin contraer (null con < 2 impactos).
  final double? sigmaMrad;

  /// σ contraída hacia la del perfil: es la que ordena el ranking.
  final double? shrunkMrad;
  final double meanRadiusMrad;

  /// Distancia del centroide de la flecha al centroide medio del perfil.
  final double offsetMrad;

  /// Variación del centroide entre sesiones (RMS, mrad); null con 1 sesión.
  final double? betweenSessionsMrad;

  /// Impactos en cm a la distancia de referencia, ya corregidos del
  /// desplazamiento de puntería, para dibujar el grupo.
  final List<Pt> points;

  int? rank; // 1.. entre las elegibles
  bool get eligible => shots >= rankMinShots && sigmaMrad != null;
  bool get reliable => eligible && sessions >= 2;
}

class ArrowRanking {
  ArrowRanking({
    required this.entries,
    required this.profileSigmaMrad,
    required this.refDistanceM,
    required this.face,
    required this.sessionCount,
  });

  /// Todas las flechas con datos: primero las elegibles por ranking, luego
  /// las que no tienen datos suficientes (por número).
  final List<ArrowRank> entries;
  final double? profileSigmaMrad;
  final int refDistanceM;
  final TargetFace? face;
  final int sessionCount;

  List<ArrowRank> get eligible => [
    for (final e in entries)
      if (e.eligible) e,
  ];
  List<ArrowRank> get top6 => eligible.take(6).toList();
  List<ArrowRank> get top3 => eligible.take(3).toList();

  /// Aviso si los datos no bastan para un Top 6 / Top 3 fiable; null si todo
  /// está en orden. La interfaz lo traduce; los números salen de
  /// `eligible.length` y [rankMinShots].
  RankingWarning? get warningCode {
    final el = eligible;
    if (entries.isEmpty) return RankingWarning.noImpacts;
    if (el.length < 3) return RankingWarning.insufficientData;
    if (el.length < 6) return RankingWarning.insufficientTop6;
    if (el.take(6).any((e) => !e.reliable)) return RankingWarning.provisional;
    return null;
  }
}

/// Motivo por el que el ranking no es del todo fiable.
enum RankingWarning {
  /// Aún no hay impactos numerados.
  noImpacts,

  /// Menos de 3 flechas con [rankMinShots] impactos.
  insufficientData,

  /// Entre 3 y 5 flechas con datos suficientes: no hay Top 6.
  insufficientTop6,

  /// Alguna flecha del Top 6 tiene datos de una sola sesión.
  provisional,
}

/// Calcula el ranking con las tandas de [samples] (se ignoran las que no sean
/// de selección de flechas o no coincidan con [profileKey]).
ArrowRanking rankArrows(List<RoundSample> samples, String profileKey) {
  final used = [
    for (final s in samples)
      if (s.mode == ShootingMode.arrowSelection &&
          s.arrowProfile?.key == profileKey)
        s,
  ]..sort((a, b) => a.date.compareTo(b.date));

  // Puntos en mrad, sin el desplazamiento de puntería de cada tanda.
  final byArrow = <int, List<({Pt p, String session})>>{};
  for (final s in used) {
    final shots = [
      for (final a in s.positioned)
        if (a.n != null) a,
    ];
    if (shots.length < rankMinRoundShots) continue;
    final pts = [
      for (final a in shots)
        Pt(cmToMrad(a.xCm!, s.distanceM), cmToMrad(a.yCm!, s.distanceM)),
    ];
    final c = centroidOf(pts);
    for (var i = 0; i < shots.length; i++) {
      byArrow.putIfAbsent(shots[i].n!, () => []).add((
        p: Pt(pts[i].x - c.x, pts[i].y - c.y),
        session: s.sessionId,
      ));
    }
  }

  final refDist = used.isEmpty ? 0 : used.last.distanceM;
  final face = used.isEmpty ? null : used.last.round.spec.face;

  // σ del perfil: suma de cuadrados / df de todas las flechas con n ≥ 2.
  var ssAll = 0.0, dfAll = 0;
  final metrics = <int, GroupMetrics>{};
  for (final e in byArrow.entries) {
    final g = GroupMetrics.of([for (final x in e.value) x.p])!;
    metrics[e.key] = g;
    if (g.n >= 2) {
      ssAll += g.ss;
      dfAll += g.n - 1;
    }
  }
  final var0 = dfAll == 0 ? null : ssAll / (2 * dfAll);

  final centroids = [for (final g in metrics.values) g.centroid];
  final profileCentroid = centroids.isEmpty
      ? const Pt(0, 0)
      : centroidOf(centroids);

  final entries = <ArrowRank>[];
  for (final e in byArrow.entries) {
    final g = metrics[e.key]!;
    final sig = g.sigma;
    double? shrunk;
    if (sig != null && var0 != null) {
      final nu = (g.n - 1).toDouble();
      shrunk = math.sqrt(
        (nu * sig * sig + rankPriorDf * var0) / (nu + rankPriorDf),
      );
    }
    // Variación entre sesiones del centroide de la flecha.
    final bySession = <String, List<Pt>>{};
    for (final x in e.value) {
      bySession.putIfAbsent(x.session, () => []).add(x.p);
    }
    double? between;
    if (bySession.length >= 2) {
      var s = 0.0;
      for (final pts in bySession.values) {
        final d = centroidOf(pts).distanceTo(g.centroid);
        s += d * d;
      }
      between = math.sqrt(s / bySession.length);
    }
    entries.add(
      ArrowRank(
        number: e.key,
        shots: g.n,
        sessions: bySession.length,
        sigmaMrad: sig,
        shrunkMrad: shrunk,
        meanRadiusMrad: g.meanRadius,
        offsetMrad: g.centroid.distanceTo(profileCentroid),
        betweenSessionsMrad: between,
        points: [
          for (final x in e.value)
            Pt(mradToCm(x.p.x, refDist), mradToCm(x.p.y, refDist)),
        ],
      ),
    );
  }

  entries.sort((a, b) {
    if (a.eligible != b.eligible) return a.eligible ? -1 : 1;
    if (a.eligible) {
      final c = a.shrunkMrad!.compareTo(b.shrunkMrad!);
      return c != 0 ? c : b.shots.compareTo(a.shots);
    }
    return a.number.compareTo(b.number);
  });
  var r = 1;
  for (final e in entries) {
    if (e.eligible) e.rank = r++;
  }
  return ArrowRanking(
    entries: entries,
    profileSigmaMrad: var0 == null ? null : math.sqrt(var0),
    refDistanceM: refDist,
    face: face,
    sessionCount: {for (final s in used) s.sessionId}.length,
  );
}
