import '../scoring.dart';
import 'match_common.dart';

class SetResult {
  const SetResult({
    required this.userArrows,
    required this.opponentArrows,
  });

  final List<Arrow> userArrows;
  final List<Arrow> opponentArrows;

  int get userTotal => totalOf(userArrows);
  int get opponentTotal => totalOf(opponentArrows);

  /// Puntos de set: 2 al ganador, 1 a cada uno si empatan.
  int get userPoints =>
      userTotal > opponentTotal ? 2 : (userTotal == opponentTotal ? 1 : 0);
  int get opponentPoints =>
      opponentTotal > userTotal ? 2 : (userTotal == opponentTotal ? 1 : 0);
}

/// Eliminatoria por sets (recurvo / desnudo): sets de 3 flechas, gana quien
/// llega primero a 6 puntos (máx. 5 sets); a 5-5 se decide con una flecha de
/// desempate.
class SetMatch {
  static const arrowsPerSet = 3;
  static const pointsToWin = 6;
  static const maxSets = 5;

  final List<SetResult> sets = [];
  ShootOffOutcome? _shootOff;
  bool _shootOffPlayed = false;

  int get userPoints => sets.fold(0, (s, r) => s + r.userPoints);
  int get opponentPoints => sets.fold(0, (s, r) => s + r.opponentPoints);

  /// ¿Hay que jugar la flecha de desempate? (5-5 tras los 5 sets)
  bool get needsShootOff =>
      sets.length == maxSets &&
      userPoints == opponentPoints &&
      !_shootOffPlayed;

  Side? get winner {
    if (userPoints >= pointsToWin) return Side.user;
    if (opponentPoints >= pointsToWin) return Side.opponent;
    if (_shootOffPlayed) {
      if (_shootOff == ShootOffOutcome.user) return Side.user;
      if (_shootOff == ShootOffOutcome.opponent) return Side.opponent;
    }
    return null;
  }

  bool get isFinished => winner != null;

  SetResult playSet(List<Arrow> user, List<Arrow> opponent) {
    if (isFinished || needsShootOff) {
      throw StateError('La eliminatoria no admite más sets');
    }
    if (user.length != arrowsPerSet || opponent.length != arrowsPerSet) {
      throw ArgumentError('Cada set tiene $arrowsPerSet flechas por tirador');
    }
    final r = SetResult(userArrows: user, opponentArrows: opponent);
    sets.add(r);
    return r;
  }

  /// Registra el desempate. Si el resultado es [ShootOffOutcome.undecided]
  /// el desempate sigue pendiente y debe repetirse con más información.
  ShootOffOutcome playShootOff({
    required int userValue,
    required int opponentValue,
    double? userDistCm,
    double? opponentDistCm,
    bool? userCloser,
    bool userIsX = false,
    bool opponentIsX = false,
  }) {
    if (!needsShootOff) throw StateError('No procede un desempate');
    final o = resolveShootOff(
      userIsX: userIsX,
      opponentIsX: opponentIsX,
      userValue: userValue,
      opponentValue: opponentValue,
      userDistCm: userDistCm,
      opponentDistCm: opponentDistCm,
      userCloser: userCloser,
    );
    if (o != ShootOffOutcome.undecided) {
      _shootOff = o;
      _shootOffPlayed = true;
    }
    return o;
  }
}
