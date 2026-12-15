import 'equipment.dart';
import 'scoring.dart';
import 'target_faces.dart';

/// Modo de tiro. Competición puntúa; Entrenamiento solo registra impactos
/// (sin puntuación ni mezcla con las estadísticas de puntos); Selección de
/// flechas registra qué flecha numerada hace cada impacto.
enum ShootingMode {
  competition('Competición'),
  training('Entrenamiento'),
  arrowSelection('Selección de flechas');

  const ShootingMode(this.label);
  final String label;

  bool get scored => this == competition;
}

/// Configuración de una tanda: diana, distancia, nº de tiradas y flechas por
/// tirada.
class RoundSpec {
  const RoundSpec({
    required this.face,
    required this.distanceM,
    required this.ends,
    required this.arrowsPerEnd,
  });

  final TargetFace face;
  final int distanceM;
  final int ends;
  final int arrowsPerEnd;

  int get totalArrows => ends * arrowsPerEnd;
  int get maxScore => totalArrows * 10;

  Map<String, dynamic> toJson() => {
    'face': face.id,
    'dist': distanceM,
    'ends': ends,
    'ape': arrowsPerEnd,
  };

  factory RoundSpec.fromJson(Map<String, dynamic> j) => RoundSpec(
    face: faceById(j['face'] as String),
    distanceM: j['dist'] as int,
    ends: j['ends'] as int,
    arrowsPerEnd: j['ape'] as int,
  );
}

/// Una tirada (serie de flechas).
class End {
  const End(this.arrows);
  final List<Arrow> arrows;

  int get total => totalOf(arrows);

  /// Flechas ordenadas de mayor a menor (X, 10 ... M).
  List<Arrow> get sorted =>
      [...arrows]..sort((a, b) => b.sortKey.compareTo(a.sortKey));
}

/// Una tanda en curso o terminada: sus tiradas y su configuración.
class SessionRound {
  const SessionRound(this.spec, [this.ends = const []]);

  final RoundSpec spec;
  final List<End> ends;

  Iterable<Arrow> get arrows => ends.expand((e) => e.arrows);
  int get total => totalOf(arrows);
  int get arrowCount => arrows.length;

  bool get isComplete =>
      ends.isNotEmpty &&
      ends.length == spec.ends &&
      ends.last.arrows.length == spec.arrowsPerEnd;

  SessionRound withArrow(Arrow a) {
    if (isComplete) throw StateError('La tanda ya está completa');
    if (ends.isEmpty || ends.last.arrows.length >= spec.arrowsPerEnd) {
      return SessionRound(spec, [
        ...ends,
        End([a]),
      ]);
    }
    return SessionRound(spec, [
      ...ends.sublist(0, ends.length - 1),
      End([...ends.last.arrows, a]),
    ]);
  }

  SessionRound withoutLastArrow() {
    if (ends.isEmpty) return this;
    final last = ends.last.arrows;
    if (last.length <= 1) {
      return SessionRound(spec, ends.sublist(0, ends.length - 1));
    }
    return SessionRound(spec, [
      ...ends.sublist(0, ends.length - 1),
      End(last.sublist(0, last.length - 1)),
    ]);
  }

  Map<String, dynamic> toJson() => {
    'spec': spec.toJson(),
    'ends': [
      for (final e in ends) [for (final a in e.arrows) a.toJson()],
    ],
  };

  factory SessionRound.fromJson(Map<String, dynamic> j) => SessionRound(
    RoundSpec.fromJson(j['spec'] as Map<String, dynamic>),
    [
      for (final e in j['ends'] as List)
        End([
          for (final a in e as List) Arrow.fromJson(a as Map<String, dynamic>),
        ]),
    ],
  );
}

/// Sesión de tiro conteado: varias tandas independientes cuyo resultado se
/// suma al final.
class ArcherySession {
  const ArcherySession({
    required this.id,
    required this.date,
    required this.bow,
    required this.rounds,
    this.name,
    this.indoor = false,
    this.mode = ShootingMode.competition,
    this.bowProfile,
    this.arrowProfile,
  });

  final String id;
  final DateTime date;
  final BowType bow;
  final String? name;

  /// Sala (18/25 m). Con compuesto activa la regla del 10 interior.
  final bool indoor;

  final ShootingMode mode;

  /// Instantánea del perfil de arco / flechas usado (null = sin perfil).
  final BowProfile? bowProfile;
  final ArrowProfile? arrowProfile;
  final List<SessionRound> rounds;

  bool get compoundInnerTen => indoor && bow == BowType.compound;

  Iterable<Arrow> get arrows => rounds.expand((r) => r.arrows);
  int get total => totalOf(arrows);
  int get arrowCount => arrows.length;
  int get maxScore => rounds.fold(0, (s, r) => s + r.spec.maxScore);
  int get plannedArrows => rounds.fold(0, (s, r) => s + r.spec.totalArrows);
  bool get isComplete => rounds.every((r) => r.isComplete);

  /// Índice de la primera tanda sin completar, o null si todas están hechas.
  int? get currentRoundIndex {
    for (var i = 0; i < rounds.length; i++) {
      if (!rounds[i].isComplete) return i;
    }
    return null;
  }

  ArcherySession _withRounds(List<SessionRound> r) => ArcherySession(
    id: id,
    date: date,
    bow: bow,
    rounds: r,
    name: name,
    indoor: indoor,
    mode: mode,
    bowProfile: bowProfile,
    arrowProfile: arrowProfile,
  );

  ArcherySession withArrow(Arrow a) {
    final i = currentRoundIndex;
    if (i == null) throw StateError('La sesión ya está completa');
    final r = [...rounds];
    r[i] = r[i].withArrow(a);
    return _withRounds(r);
  }

  ArcherySession withoutLastArrow() {
    for (var i = rounds.length - 1; i >= 0; i--) {
      if (rounds[i].arrowCount > 0) {
        final r = [...rounds];
        r[i] = r[i].withoutLastArrow();
        return _withRounds(r);
      }
    }
    return this;
  }

  Map<String, dynamic> toJson() => {
    'schema': 2,
    'id': id,
    'date': date.toIso8601String(),
    'bow': bow.name,
    if (name != null) 'name': name,
    'indoor': indoor,
    if (mode != ShootingMode.competition) 'mode': mode.name,
    if (bowProfile != null) 'bowProfile': bowProfile!.toJson(),
    if (arrowProfile != null) 'arrowProfile': arrowProfile!.toJson(),
    'rounds': [for (final r in rounds) r.toJson()],
  };

  factory ArcherySession.fromJson(Map<String, dynamic> j) {
    final schema = j['schema'];
    if (schema is int && schema > 2) {
      throw const FormatException('Sesión de una versión más nueva');
    }
    return ArcherySession._fromJson(j);
  }

  factory ArcherySession._fromJson(Map<String, dynamic> j) => ArcherySession(
    id: j['id'] as String,
    date: DateTime.parse(j['date'] as String),
    bow: BowType.values.byName(j['bow'] as String),
    name: j['name'] as String?,
    indoor: j['indoor'] == true,
    mode: _modeFrom(j['mode']),
    bowProfile: j['bowProfile'] == null
        ? null
        : BowProfile.fromJson(j['bowProfile'] as Map<String, dynamic>),
    arrowProfile: j['arrowProfile'] == null
        ? null
        : ArrowProfile.fromJson(j['arrowProfile'] as Map<String, dynamic>),
    rounds: [
      for (final r in j['rounds'] as List)
        SessionRound.fromJson(r as Map<String, dynamic>),
    ],
  );
}

/// Ausente = Competición (sesiones antiguas); un modo desconocido se rechaza
/// para no mezclar impactos sin puntuar con las puntuaciones.
ShootingMode _modeFrom(Object? raw) {
  if (raw == null) return ShootingMode.competition;
  for (final m in ShootingMode.values) {
    if (m.name == raw) return m;
  }
  throw FormatException('Modo de tiro desconocido: $raw');
}
