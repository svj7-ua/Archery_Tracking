enum Side { user, opponent }

/// Resultado de una flecha de desempate (shoot-off).
enum ShootOffOutcome { user, opponent, undecided }

/// Resuelve un desempate: gana el valor más alto; si empatan, la flecha más
/// cercana al centro. Si empatan en valor y no hay distancias ni
/// [userCloser], devuelve [ShootOffOutcome.undecided] (la UI debe preguntar
/// al usuario cuál está más cerca).
ShootOffOutcome resolveShootOff({
  required int userValue,
  required int opponentValue,
  double? userDistCm,
  double? opponentDistCm,
  bool? userCloser,
  bool userIsX = false,
  bool opponentIsX = false,
}) {
  if (userValue != opponentValue) {
    return userValue > opponentValue
        ? ShootOffOutcome.user
        : ShootOffOutcome.opponent;
  }
  // Mismo valor: una X (10 interior) gana a un 10 normal.
  if (userIsX != opponentIsX) {
    return userIsX ? ShootOffOutcome.user : ShootOffOutcome.opponent;
  }
  if (userDistCm != null && opponentDistCm != null) {
    if (userDistCm == opponentDistCm) return ShootOffOutcome.undecided;
    return userDistCm < opponentDistCm
        ? ShootOffOutcome.user
        : ShootOffOutcome.opponent;
  }
  if (userCloser != null) {
    return userCloser ? ShootOffOutcome.user : ShootOffOutcome.opponent;
  }
  return ShootOffOutcome.undecided;
}
