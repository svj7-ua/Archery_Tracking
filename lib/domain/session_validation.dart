import 'scoring.dart';
import 'session_models.dart';

final _idPattern = RegExp(r'^[A-Za-z0-9_-]{1,64}$');

const maxRounds = 8;
const maxEndsPerRound = 60;
const maxArrowsPerEnd = 12;
const maxNameLength = 100;

/// Comprueba que una sesión es coherente. Se usa al importar datos de fuera
/// (los `assert` del modelo no existen en release). Lanza [FormatException].
void validateSession(ArcherySession s) {
  if (!_idPattern.hasMatch(s.id)) {
    throw const FormatException('Id de sesión no válido');
  }
  if ((s.name?.length ?? 0) > maxNameLength) {
    throw const FormatException('Nombre demasiado largo');
  }
  if (s.rounds.isEmpty || s.rounds.length > maxRounds) {
    throw const FormatException('Número de tandas no válido');
  }
  if (s.mode == ShootingMode.arrowSelection && s.arrowProfile == null) {
    throw const FormatException('Selección de flechas sin perfil de flechas');
  }
  if ((s.bowProfile?.name.length ?? 0) > maxNameLength ||
      (s.arrowProfile?.name.length ?? 0) > maxNameLength) {
    throw const FormatException('Nombre de perfil demasiado largo');
  }
  final ap = s.arrowProfile;
  if (ap != null && (ap.count < 1 || ap.count > 99)) {
    throw const FormatException("Número de flechas del perfil no válido");
  }
  if (ap != null && ap.extra.length > 20) {
    throw const FormatException("Perfil con demasiados parámetros");
  }
  final maxN = ap?.count ?? 0;
  // Mismas reglas que la pantalla de configuración: «sala» solo con
  // distancias de recinto cubierto.
  if (s.indoor && s.rounds.any((r) => r.spec.distanceM > 25)) {
    throw const FormatException('Sala con distancias de más de 25 m');
  }
  for (final r in s.rounds) {
    final spec = r.spec;
    if (spec.ends < 1 ||
        spec.ends > maxEndsPerRound ||
        spec.arrowsPerEnd < 1 ||
        spec.arrowsPerEnd > maxArrowsPerEnd ||
        spec.distanceM < 1 ||
        spec.distanceM > 200) {
      throw const FormatException('Configuración de tanda no válida');
    }
    if (r.ends.length > spec.ends) {
      throw const FormatException('Hay más tiradas que las previstas');
    }
    for (var i = 0; i < r.ends.length; i++) {
      final arrows = r.ends[i].arrows;
      final isLast = i == r.ends.length - 1;
      if (arrows.isEmpty ||
          arrows.length > spec.arrowsPerEnd ||
          (!isLast && arrows.length != spec.arrowsPerEnd)) {
        throw const FormatException(
          'Tirada con un número de flechas no válido',
        );
      }
      for (final a in arrows) {
        _validateArrow(a, spec.face.minValue, spec.face.spots);
        final n = a.n;
        if (n != null && (n < 1 || n > maxN)) {
          throw const FormatException('Número de flecha no válido');
        }
        if (s.mode == ShootingMode.arrowSelection && n == null) {
          throw const FormatException('Flecha sin número');
        }
        // Con el 10 interior no existe un 10 que no sea X.
        if (s.compoundInnerTen && a.value == 10 && !a.isX) {
          throw const FormatException(
            '10 no válido con la regla del 10 interior',
          );
        }
      }
    }
  }
}

void _validateArrow(Arrow a, int minValue, int spots) {
  final validValue = a.value == 0 || (a.value >= minValue && a.value <= 10);
  if (!validValue || (a.isX && a.value != 10)) {
    throw const FormatException('Valor de flecha no válido');
  }
  if (a.spot < 0 || a.spot >= spots) {
    throw const FormatException('Spot no válido');
  }
  if (a.hasPosition) {
    final ok =
        a.xCm!.isFinite &&
        a.yCm!.isFinite &&
        a.xCm!.abs() < 500 &&
        a.yCm!.abs() < 500;
    if (!ok) throw const FormatException('Posición de flecha no válida');
  }
}
