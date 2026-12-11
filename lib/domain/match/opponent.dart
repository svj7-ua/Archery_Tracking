import 'dart:math' as math;

import '../scoring.dart';
import '../target_faces.dart';

/// Estilo de eliminatoria; determina qué tabla de rangos usa el rival.
enum MatchStyle { sets, cumulative }

enum OpponentLevel {
  beginner('Principiante', 0.10),
  intermediate('Intermedio', 0.20),
  advanced('Avanzado', 0.30),
  elite('Élite', 0.40),
  olympic('Olímpico', 0.50);

  const OpponentLevel(this.label, this.xChance);
  final String label;

  /// Probabilidad de que un 10 del rival sea X.
  final double xChance;

  /// Rango [min, max] del total de una tirada de 3 flechas.
  /// A mayor nivel, el rango es más estrecho y más cercano a 30.
  (int, int) range(MatchStyle style) => switch ((this, style)) {
    (OpponentLevel.beginner, MatchStyle.sets) => (15, 22),
    (OpponentLevel.intermediate, MatchStyle.sets) => (20, 25),
    (OpponentLevel.advanced, MatchStyle.sets) => (24, 28),
    (OpponentLevel.elite, MatchStyle.sets) => (26, 29),
    (OpponentLevel.olympic, MatchStyle.sets) => (28, 30),
    (OpponentLevel.beginner, MatchStyle.cumulative) => (20, 25),
    (OpponentLevel.intermediate, MatchStyle.cumulative) => (24, 27),
    (OpponentLevel.advanced, MatchStyle.cumulative) => (26, 29),
    (OpponentLevel.elite, MatchStyle.cumulative) => (28, 30),
    (OpponentLevel.olympic, MatchStyle.cumulative) => (29, 30),
  };
}

/// Rival simulado. Recibe un [math.Random] para poder fijar la semilla en
/// los tests.
class Opponent {
  Opponent(
    this.level,
    this.style, {
    this.face = wa122,
    this.compoundInnerTen = false,
    math.Random? random,
  }) : _rnd = random ?? math.Random();

  final OpponentLevel level;
  final MatchStyle style;

  /// Diana en la que se tira (el rival no puede sacar valores que no existen
  /// en ella, p. ej. menos de 5 en la reducida de 80 cm).
  final TargetFace face;

  /// Compuesto en sala: todo 10 del rival es X (el 10 exterior valdría 9).
  final bool compoundInnerTen;
  final math.Random _rnd;

  /// Total de una tirada: distribución triangular dentro del rango con la
  /// moda en el 70 % superior (sesgo hacia la zona media-alta).
  int sampleEndTotal() {
    final (lo, hi) = level.range(style);
    if (lo == hi) return lo;
    final mode = lo + 0.7 * (hi - lo);
    final u = _rnd.nextDouble();
    // Se muestrea en [lo-0.5, hi+0.5] para que los extremos no tengan la
    // mitad de probabilidad al redondear.
    final a = lo - 0.5, b = hi + 0.5, m = mode;
    final fc = (m - a) / (b - a);
    final x = u < fc
        ? a + math.sqrt(u * (b - a) * (m - a))
        : b - math.sqrt((1 - u) * (b - a) * (b - m));
    return x.round().clamp(lo, hi);
  }

  /// Tirada de 3 flechas cuyo total cae dentro del rango del nivel.
  List<Arrow> shootEnd() {
    final total = sampleEndTotal();
    final values = [10, 10, 10];
    var deficit = 30 - total;
    // Ninguna flecha baja del mínimo que existe en la diana.
    final floor = face.minValue;
    var guard = 0;
    while (deficit > 0 && guard++ < 1000) {
      final i = _rnd.nextInt(3);
      if (values[i] > floor) {
        values[i]--;
        deficit--;
      }
    }
    final arrows = [
      for (final v in values)
        v == 10 && (compoundInnerTen || _rnd.nextDouble() < level.xChance)
            ? const Arrow(10, isX: true)
            : Arrow(v),
    ];
    arrows.sort((a, b) => b.sortKey.compareTo(a.sortKey));
    return arrows;
  }

  /// Flecha de desempate con posición (para comparar distancias al centro).
  Arrow shootOffArrow() {
    final (lo, hi) = level.range(style);
    final meanArrow = (lo + hi) / 2 / 3;
    // Normal(meanArrow, 0.8) por Box-Muller.
    final g =
        math.sqrt(-2 * math.log(1 - _rnd.nextDouble())) *
        math.cos(2 * math.pi * _rnd.nextDouble());
    final value = (meanArrow + 0.8 * g).round().clamp(face.minValue, 10);
    final inner = value == 10 ? 0.0 : face.ringOuterRadius(value + 1);
    final outer = face.ringOuterRadius(value);
    // Radio uniforme por área dentro del anillo.
    final r = math.sqrt(
      inner * inner + _rnd.nextDouble() * (outer * outer - inner * inner),
    );
    final angle = _rnd.nextDouble() * 2 * math.pi;
    return scoreArrow(
      face,
      r * math.cos(angle),
      r * math.sin(angle),
      compoundInnerTen: compoundInnerTen,
    );
  }
}
