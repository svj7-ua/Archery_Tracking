import '../scoring.dart';
import 'match_common.dart';

/// Eliminatoria de compuesto por puntuación acumulada: 5 tiradas de 3
/// flechas (máx. 150). Si hay empate se decide con una flecha de desempate.
class CumulativeMatch {
  static const arrowsPerEnd = 3;
  static const totalEnds = 5;

  final List<List<Arrow>> userEnds = [];
  final List<List<Arrow>> opponentEnds = [];
  ShootOffOutcome? _shootOff;
  bool _shootOffPlayed = false;

  int get userTotal => userEnds.fold(0, (s, e) => s + totalOf(e));
  int get opponentTotal => opponentEnds.fold(0, (s, e) => s + totalOf(e));
  int get endsPlayed => userEnds.length;

  bool get needsShootOff =>
      endsPlayed == totalEnds && userTotal == opponentTotal && !_shootOffPlayed;

  Side? get winner {
    if (endsPlayed < totalEnds) return null;
    if (userTotal != opponentTotal) {
      return userTotal > opponentTotal ? Side.user : Side.opponent;
    }
    if (_shootOffPlayed) {
      return _shootOff == ShootOffOutcome.user ? Side.user : Side.opponent;
    }
    return null;
  }

  bool get isFinished => winner != null;

  void playEnd(List<Arrow> user, List<Arrow> opponent) {
    if (endsPlayed >= totalEnds) {
      throw StateError('La eliminatoria ya tiene las $totalEnds tiradas');
    }
    if (user.length != arrowsPerEnd || opponent.length != arrowsPerEnd) {
      throw ArgumentError('Cada tirada tiene $arrowsPerEnd flechas');
    }
    userEnds.add(user);
    opponentEnds.add(opponent);
  }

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
