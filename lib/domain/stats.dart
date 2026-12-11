import 'dart:math' as math;

import 'scoring.dart';
import 'session_models.dart';

class ArrowStats {
  const ArrowStats({
    required this.count,
    required this.total,
    required this.xCount,
    required this.tenCount,
    required this.missCount,
    required this.histogram,
  });

  final int count;
  final int total;

  /// Nº de X (10 interiores).
  final int xCount;

  /// Nº de 10 **incluyendo** las X (como en las hojas oficiales).
  final int tenCount;
  final int missCount;

  /// Conteo por etiqueta: 'X', '10' ... '1', 'M'.
  final Map<String, int> histogram;

  double get average => count == 0 ? 0 : total / count;
}

const histogramLabels = [
  'X',
  '10',
  '9',
  '8',
  '7',
  '6',
  '5',
  '4',
  '3',
  '2',
  '1',
  'M',
];

ArrowStats computeStats(Iterable<Arrow> arrows) {
  final hist = {for (final l in histogramLabels) l: 0};
  var count = 0, total = 0, x = 0, ten = 0, miss = 0;
  for (final a in arrows) {
    count++;
    total += a.value;
    if (a.isX) x++;
    if (a.value == 10) ten++;
    if (a.isMiss) miss++;
    hist[a.label] = hist[a.label]! + 1;
  }
  return ArrowStats(
    count: count,
    total: total,
    xCount: x,
    tenCount: ten,
    missCount: miss,
    histogram: hist,
  );
}

/// Agrupación de las flechas que tienen posición.
class GroupStats {
  const GroupStats({
    required this.n,
    required this.centerXCm,
    required this.centerYCm,
    required this.meanRadiusCm,
    required this.sdXCm,
    required this.sdYCm,
  });

  final int n;

  /// Centro del grupo respecto al centro de la diana (cm).
  final double centerXCm;
  final double centerYCm;

  /// Distancia media de las flechas al centro del grupo (cm); mide la
  /// dispersión independientemente del sesgo.
  final double meanRadiusCm;

  /// Desviación típica horizontal / vertical (cm).
  final double sdXCm;
  final double sdYCm;

  /// Desviación del centro del grupo respecto al centro de la diana (cm).
  double get biasCm => math.sqrt(centerXCm * centerXCm + centerYCm * centerYCm);
}

/// Devuelve null si no hay ninguna flecha con posición.
GroupStats? computeGroup(Iterable<Arrow> arrows) {
  final pts = arrows.where((a) => a.hasPosition).toList();
  if (pts.isEmpty) return null;
  final n = pts.length;
  final cx = pts.fold(0.0, (s, a) => s + a.xCm!) / n;
  final cy = pts.fold(0.0, (s, a) => s + a.yCm!) / n;
  final meanR =
      pts.fold(
        0.0,
        (s, a) =>
            s + math.sqrt(math.pow(a.xCm! - cx, 2) + math.pow(a.yCm! - cy, 2)),
      ) /
      n;
  double sd(double Function(Arrow) f, double c) => n < 2
      ? 0
      : math.sqrt(pts.fold(0.0, (s, a) => s + math.pow(f(a) - c, 2)) / (n - 1));
  return GroupStats(
    n: n,
    centerXCm: cx,
    centerYCm: cy,
    meanRadiusCm: meanR,
    sdXCm: sd((a) => a.xCm!, cx),
    sdYCm: sd((a) => a.yCm!, cy),
  );
}

/// Media por flecha de cada tirada de una tanda (para ver la evolución).
List<double> endAverages(SessionRound round) => [
  for (final e in round.ends)
    e.arrows.isEmpty ? 0.0 : e.total / e.arrows.length,
];
