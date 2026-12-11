import 'dart:math' as math;

import 'target_faces.dart';

/// Una flecha: valor (0 = M, 1..10) más X y, opcionalmente, su posición en cm
/// respecto al centro del spot (x derecha, y arriba).
class Arrow {
  const Arrow(
    this.value, {
    this.isX = false,
    this.xCm,
    this.yCm,
    this.spot = 0,
  }) : assert(value >= 0 && value <= 10),
       assert(!isX || value == 10);

  const Arrow.miss({this.xCm, this.yCm, this.spot = 0})
    : value = 0,
      isX = false;

  final int value;
  final bool isX;
  final double? xCm;
  final double? yCm;
  final int spot;

  bool get isMiss => value == 0;
  bool get hasPosition => xCm != null && yCm != null;

  /// Distancia al centro (cm), si hay posición.
  double? get distanceCm =>
      hasPosition ? math.sqrt(xCm! * xCm! + yCm! * yCm!) : null;

  String get label => isX ? 'X' : (isMiss ? 'M' : '$value');

  /// Orden de mayor a menor como en la hoja oficial: X, 10, 9 ... 1, M.
  int get sortKey => isX ? 11 : value;

  /// Crea una flecha numérica a partir de su etiqueta ('X', '10'..'1', 'M').
  factory Arrow.fromLabel(String label) {
    switch (label.toUpperCase()) {
      case 'X':
        return const Arrow(10, isX: true);
      case 'M':
        return const Arrow.miss();
      default:
        return Arrow(int.parse(label));
    }
  }

  Arrow withoutPosition() => Arrow(value, isX: isX, spot: spot);

  Map<String, dynamic> toJson() => {
    'v': value,
    if (isX) 'x': true,
    if (xCm != null) 'px': xCm,
    if (yCm != null) 'py': yCm,
    if (spot != 0) 's': spot,
  };

  factory Arrow.fromJson(Map<String, dynamic> j) => Arrow(
    j['v'] as int,
    isX: j['x'] == true,
    xCm: (j['px'] as num?)?.toDouble(),
    yCm: (j['py'] as num?)?.toDouble(),
    spot: (j['s'] as int?) ?? 0,
  );

  @override
  bool operator ==(Object other) =>
      other is Arrow &&
      other.value == value &&
      other.isX == isX &&
      other.xCm == xCm &&
      other.yCm == yCm &&
      other.spot == spot;

  @override
  int get hashCode => Object.hash(value, isX, xCm, yCm, spot);

  @override
  String toString() => label;
}

/// Calcula la puntuación de una flecha clavada en ([xCm], [yCm]) respecto al
/// centro del spot.
///
/// - Regla de la línea: si la flecha toca la línea entre dos anillos vale el
///   valor más alto (se usa `<=` en los radios). [arrowRadiusCm] permite
///   compensar el grosor del asta (se resta a la distancia medida).
/// - [compoundInnerTen]: en sala con compuesto solo puntúa 10 el 10 interior
///   (X); el anillo exterior del 10 cuenta como 9.
Arrow scoreArrow(
  TargetFace face,
  double xCm,
  double yCm, {
  bool compoundInnerTen = false,
  double arrowRadiusCm = 0,
  int spot = 0,
}) {
  final r = math.max(
    0.0,
    math.sqrt(xCm * xCm + yCm * yCm) - arrowRadiusCm,
  );
  // Tolerancia para que una flecha exactamente en la línea (p. ej. 18,3 cm)
  // no falle por redondeo de coma flotante (6,1 no es representable).
  const eps = 1e-9;
  if (r <= face.xRadiusCm + eps) {
    return Arrow(10, isX: true, xCm: xCm, yCm: yCm, spot: spot);
  }
  for (var v = 10; v >= face.minValue; v--) {
    if (r <= face.ringOuterRadius(v) + eps) {
      final value = (compoundInnerTen && v == 10) ? 9 : v;
      return Arrow(value, xCm: xCm, yCm: yCm, spot: spot);
    }
  }
  return Arrow.miss(xCm: xCm, yCm: yCm, spot: spot);
}

/// Suma de una lista de flechas (X cuenta 10, M cuenta 0).
int totalOf(Iterable<Arrow> arrows) =>
    arrows.fold(0, (sum, a) => sum + a.value);
