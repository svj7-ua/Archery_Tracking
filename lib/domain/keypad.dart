import 'scoring.dart';
import 'target_faces.dart';

/// Valores que se pueden anotar en una diana, de mayor a menor: X, 10 ... el
/// mínimo de la diana, M.
///
/// Con el 10 interior (compuesto en sala) no existe un "10" aparte de la X:
/// el 10 exterior puntúa 9.
List<Arrow> keypadArrows(TargetFace face, {bool compoundInnerTen = false}) => [
  const Arrow(10, isX: true),
  if (!compoundInnerTen) const Arrow(10),
  for (var v = 9; v >= face.minValue; v--) Arrow(v),
  const Arrow.miss(),
];
