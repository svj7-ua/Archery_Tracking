import 'session_models.dart';
import 'target_faces.dart';

/// Plantilla rápida: rellena la configuración de la sesión (editable).
class RoundTemplate {
  const RoundTemplate({
    required this.id,
    required this.name,
    required this.rounds,
    this.indoor = false,
    this.bows = BowType.values,
  });

  /// Identificador estable; el nombre visible se traduce en la UI.
  final String id;

  /// Nombre por defecto (español), solo de referencia.
  final String name;
  final List<RoundSpec> rounds;
  final bool indoor;

  /// Arcos para los que la ronda es oficial.
  final List<BowType> bows;
}

const roundTemplates = <RoundTemplate>[
  RoundTemplate(
    id: 'r70',
    name: 'Ronda 70 m (72 flechas)',
    bows: [BowType.recurve],
    rounds: [
      RoundSpec(face: wa122, distanceM: 70, ends: 6, arrowsPerEnd: 6),
      RoundSpec(face: wa122, distanceM: 70, ends: 6, arrowsPerEnd: 6),
    ],
  ),
  RoundTemplate(
    id: 'c50',
    name: 'Ronda 50 m compuesto (72 flechas)',
    bows: [BowType.compound],
    rounds: [
      RoundSpec(face: wa80Reduced, distanceM: 50, ends: 6, arrowsPerEnd: 6),
      RoundSpec(face: wa80Reduced, distanceM: 50, ends: 6, arrowsPerEnd: 6),
    ],
  ),
  RoundTemplate(
    id: 'b50',
    name: 'Ronda 50 m desnudo (72 flechas)',
    bows: [BowType.barebow],
    rounds: [
      RoundSpec(face: wa122, distanceM: 50, ends: 6, arrowsPerEnd: 6),
      RoundSpec(face: wa122, distanceM: 50, ends: 6, arrowsPerEnd: 6),
    ],
  ),
  RoundTemplate(
    id: 'i18t',
    name: 'Sala 18 m triple (60 flechas)',
    indoor: true,
    bows: [BowType.recurve, BowType.compound],
    rounds: [
      RoundSpec(face: wa40Triple, distanceM: 18, ends: 10, arrowsPerEnd: 3),
      RoundSpec(face: wa40Triple, distanceM: 18, ends: 10, arrowsPerEnd: 3),
    ],
  ),
  RoundTemplate(
    id: 'i18',
    name: 'Sala 18 m diana única (60 flechas)',
    indoor: true,
    rounds: [
      RoundSpec(face: wa40, distanceM: 18, ends: 10, arrowsPerEnd: 3),
      RoundSpec(face: wa40, distanceM: 18, ends: 10, arrowsPerEnd: 3),
    ],
  ),
  RoundTemplate(
    id: 'i25',
    name: 'Sala 25 m (60 flechas)',
    indoor: true,
    rounds: [
      RoundSpec(face: wa60, distanceM: 25, ends: 10, arrowsPerEnd: 3),
      RoundSpec(face: wa60, distanceM: 25, ends: 10, arrowsPerEnd: 3),
    ],
  ),
  RoundTemplate(
    id: 'r1440',
    name: 'Ronda 1440 (144 flechas)',
    bows: [BowType.recurve],
    rounds: [
      RoundSpec(face: wa122, distanceM: 90, ends: 6, arrowsPerEnd: 6),
      RoundSpec(face: wa122, distanceM: 70, ends: 6, arrowsPerEnd: 6),
      RoundSpec(face: wa80, distanceM: 50, ends: 6, arrowsPerEnd: 6),
      RoundSpec(face: wa80, distanceM: 30, ends: 6, arrowsPerEnd: 6),
    ],
  ),
];
