/// Estadística de agrupaciones (dominio puro). Metodología documentada en
/// `.claude/docs/design/001-feature-expansion.md`.
///
/// Unidades: los puntos están en cm sobre la diana. Para comparar grupos de
/// distintas distancias se usa el **mrad** (milirradián): 1 mrad = 1 mm a
/// 1 m, es decir `mrad = 10 · cm / distanciaM`.
library;

import 'dart:math' as math;

class Pt {
  const Pt(this.x, this.y);
  final double x;
  final double y;

  double distanceTo(Pt o) =>
      math.sqrt((x - o.x) * (x - o.x) + (y - o.y) * (y - o.y));
}

/// cm → mrad a [distanceM] metros.
double cmToMrad(double cm, int distanceM) => 10 * cm / distanceM;

/// mrad → cm a [distanceM] metros.
double mradToCm(double mrad, int distanceM) => mrad * distanceM / 10;

double mean(Iterable<double> v) {
  var s = 0.0, n = 0;
  for (final x in v) {
    s += x;
    n++;
  }
  return n == 0 ? 0 : s / n;
}

double median(List<double> v) {
  if (v.isEmpty) return 0;
  final s = [...v]..sort();
  final m = s.length ~/ 2;
  return s.length.isOdd ? s[m] : (s[m - 1] + s[m]) / 2;
}

Pt centroidOf(List<Pt> pts) =>
    Pt(mean(pts.map((p) => p.x)), mean(pts.map((p) => p.y)));

/// Métricas de un grupo de impactos (todos con la misma unidad).
class GroupMetrics {
  const GroupMetrics({
    required this.n,
    required this.centroid,
    required this.meanRadius,
    required this.ss,
  });

  final int n;
  final Pt centroid;

  /// Distancia media al centroide del grupo.
  final double meanRadius;

  /// Suma de cuadrados de las distancias al centroide (Σ d²).
  final double ss;

  /// Desviación radial σ (insesgada): `sqrt(Σd² / (2(n−1)))`. Es la σ por eje
  /// de una dispersión circular y no depende (en promedio) de n. Null si
  /// n < 2.
  double? get sigma => n < 2 ? null : math.sqrt(ss / (2 * (n - 1)));

  static GroupMetrics? of(List<Pt> pts) {
    if (pts.isEmpty) return null;
    final c = centroidOf(pts);
    var ss = 0.0, sumD = 0.0;
    for (final p in pts) {
      final d = p.distanceTo(c);
      ss += d * d;
      sumD += d;
    }
    return GroupMetrics(
      n: pts.length,
      centroid: c,
      meanRadius: sumD / pts.length,
      ss: ss,
    );
  }
}

/// Cuantil de una χ² con [k] grados de libertad (aproximación de
/// Wilson–Hilferty; error ~7 % con k = 2 y < 1 % con k ≥ 10). [z] es el
/// cuantil normal.
double chi2Quantile(double z, double k) {
  final a = 2 / (9 * k);
  final t = 1 - a + z * math.sqrt(a);
  return k * t * t * t;
}

/// Cuantil normal del 90 % (intervalos bilaterales del 80 %).
const z90 = 1.2815515655446004;

/// Dispersión acumulada de varios grupos. Cada grupo se centra en su propio
/// centroide (el desplazamiento de puntería entre sesiones no cuenta como
/// dispersión) y se suman sumas de cuadrados y grados de libertad.
class PooledDispersion {
  int shots = 0;
  int groups = 0;
  int df = 0;
  double ss = 0;

  /// Añade un grupo; los de un solo punto no aportan información de
  /// dispersión y se ignoran.
  void add(List<Pt> pts) {
    final g = GroupMetrics.of(pts);
    if (g == null || g.n < 2) return;
    shots += g.n;
    groups++;
    df += g.n - 1;
    ss += g.ss;
  }

  double? get sigma => df == 0 ? null : math.sqrt(ss / (2 * df));

  /// Intervalo de confianza del 80 % de σ.
  (double, double)? get interval80 {
    if (df == 0) return null;
    final k = 2.0 * df;
    final lo = math.sqrt(ss / chi2Quantile(z90, k));
    final hi = math.sqrt(ss / chi2Quantile(-z90, k));
    return (lo, hi);
  }
}

/// Resultado de la detección de atípicos de un grupo.
class OutlierResult {
  const OutlierResult({
    required this.flags,
    required this.applied,
    required this.note,
  });

  /// Misma longitud y orden que los puntos; true = atípico (excluido de las
  /// métricas ajustadas, pero nunca borrado).
  final List<bool> flags;

  /// false si el grupo era demasiado pequeño para aplicar el método.
  final bool applied;
  final String note;

  int get excluded => flags.where((f) => f).length;
}

const outlierMinShots = 8;
const outlierThreshold = 3.5;

/// Atípicos por MAD (desviación absoluta mediana) sobre la distancia de cada
/// impacto al **centro mediano** del grupo (mediana por coordenadas):
///
///   z = 0,6745 · (d − mediana(d)) / MAD(d)
///
/// Un impacto es atípico si z > 3,5 (Iglewicz–Hoaglin). Solo se marca el lado
/// lejano: un impacto inusualmente cercano al centro nunca se excluye. Si
/// MAD = 0 se usa 1,2533 · desviación absoluta media. Con menos de
/// [outlierMinShots] impactos no se aplica (muestra insuficiente).
OutlierResult detectOutliers(List<Pt> pts) {
  final none = List<bool>.filled(pts.length, false);
  if (pts.length < outlierMinShots) {
    return OutlierResult(
      flags: none,
      applied: false,
      note: 'Menos de $outlierMinShots impactos: no se excluye ninguno.',
    );
  }
  final c = Pt(
    median(pts.map((p) => p.x).toList()),
    median(pts.map((p) => p.y).toList()),
  );
  final d = [for (final p in pts) p.distanceTo(c)];
  final med = median(d);
  final dev = [for (final v in d) (v - med).abs()];
  final mad = median(dev);
  final scale = mad > 0 ? mad / 0.6745 : 1.2533 * mean(dev);
  if (scale <= 0) {
    return OutlierResult(flags: none, applied: true, note: 'Sin atípicos.');
  }
  final flags = [for (final v in d) (v - med) / scale > outlierThreshold];
  return OutlierResult(
    flags: flags,
    applied: true,
    note:
        'MAD sobre la distancia al centro mediano, umbral z > '
        '$outlierThreshold.',
  );
}
