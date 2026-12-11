/// Catálogo de dianas y distancias según World Archery (WA).
///
/// Geometría común: el ancho de cada anillo es `diámetro / 20` cm. El anillo
/// de valor `v` llega hasta un radio de `(11 - v) * anchoAnillo`. El X (10
/// interior) tiene radio `anchoAnillo / 2`. Las dianas reducidas y triples
/// simplemente omiten los anillos exteriores (`minValue`).
library;

enum BowType {
  recurve('Recurvo'),
  compound('Compuesto'),
  barebow('Desnudo');

  const BowType(this.label);
  final String label;
}

class TargetFace {
  const TargetFace({
    required this.id,
    required this.name,
    required this.diameterCm,
    required this.minValue,
    required this.officialDistances,
    this.spots = 1,
  });

  final String id;
  final String name;

  /// Diámetro nominal de la diana (cm). En las triples es el de la diana
  /// completa; cada spot usa la misma geometría de anillos.
  final double diameterCm;

  /// Valor del anillo más exterior que puntúa (1 en diana completa, 5 en
  /// reducida de 80, 6 en triple).
  final int minValue;

  /// Número de spots (3 en la triple vertical).
  final int spots;

  /// Distancias oficiales en las que se usa (m).
  final List<int> officialDistances;

  double get ringWidthCm => diameterCm / 20;

  /// Radio exterior del anillo de valor [value] (cm).
  double ringOuterRadius(int value) => (11 - value) * ringWidthCm;

  /// Radio del X / 10 interior (cm).
  double get xRadiusCm => ringWidthCm / 2;

  /// Radio total puntuable de un spot (cm).
  double get scoringRadiusCm => ringOuterRadius(minValue);

  /// Valores enteros válidos en esta diana, de mayor a menor (sin X ni M).
  List<int> get values => [for (var v = 10; v >= minValue; v--) v];

  @override
  String toString() => name;
}

const wa122 = TargetFace(
  id: 'wa122',
  name: '122 cm',
  diameterCm: 122,
  minValue: 1,
  officialDistances: [90, 70, 60, 50],
);

const wa80 = TargetFace(
  id: 'wa80',
  name: '80 cm',
  diameterCm: 80,
  minValue: 1,
  officialDistances: [50, 40, 30],
);

const wa80Reduced = TargetFace(
  id: 'wa80r',
  name: '80 cm reducida (5-10)',
  diameterCm: 80,
  minValue: 5,
  officialDistances: [50],
);

const wa60 = TargetFace(
  id: 'wa60',
  name: '60 cm',
  diameterCm: 60,
  minValue: 1,
  officialDistances: [25],
);

const wa40 = TargetFace(
  id: 'wa40',
  name: '40 cm',
  diameterCm: 40,
  minValue: 1,
  officialDistances: [18],
);

const wa40Triple = TargetFace(
  id: 'wa40t',
  name: '40 cm triple vertical (6-10)',
  diameterCm: 40,
  minValue: 6,
  spots: 3,
  officialDistances: [18],
);

const allFaces = <TargetFace>[
  wa122,
  wa80,
  wa80Reduced,
  wa60,
  wa40,
  wa40Triple,
];

/// Distancias estándar seleccionables (m), de mayor a menor.
const standardDistances = <int>[90, 70, 60, 50, 40, 30, 25, 18];

/// Lanza [FormatException] si el id no existe: así una sesión guardada con
/// una diana desconocida no se reinterpreta en silencio como otra.
TargetFace faceById(String id) {
  for (final f in allFaces) {
    if (f.id == id) return f;
  }
  throw FormatException('Diana desconocida: $id');
}
