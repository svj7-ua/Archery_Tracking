/// Muestras (una por tanda) y filtros de estadísticas.
library;

import '../equipment.dart';
import '../scoring.dart';
import '../session_models.dart';
import '../target_faces.dart';
import 'geometry.dart';

/// Una tanda de una sesión con el contexto necesario para analizarla. Los
/// filtros y las estadísticas trabajan sobre tandas (no sesiones enteras)
/// porque una sesión puede tener tandas a distintas distancias.
class RoundSample {
  const RoundSample({
    required this.session,
    required this.round,
    required this.index,
  });

  final ArcherySession session;
  final SessionRound round;
  final int index;

  String get sessionId => session.id;
  DateTime get date => session.date;
  ShootingMode get mode => session.mode;
  int get distanceM => round.spec.distanceM;
  String get faceId => round.spec.face.id;
  BowProfile? get bowProfile => session.bowProfile;
  ArrowProfile? get arrowProfile => session.arrowProfile;

  /// Impactos con posición, en orden de tiro.
  List<Arrow> get positioned => [
    for (final a in round.arrows)
      if (a.hasPosition) a,
  ];

  List<Pt> get points => [for (final a in positioned) Pt(a.xCm!, a.yCm!)];
}

List<RoundSample> samplesOf(Iterable<ArcherySession> sessions) => [
  for (final s in sessions)
    for (var i = 0; i < s.rounds.length; i++)
      if (s.rounds[i].arrowCount > 0)
        RoundSample(session: s, round: s.rounds[i], index: i),
];

/// Filtros combinables de estadísticas. Un conjunto vacío = sin restricción.
/// Los perfiles se filtran por **id** (todas sus revisiones); [noBow] /
/// [noArrow] permiten además elegir las sesiones sin perfil.
class StatsFilter {
  const StatsFilter({
    this.from,
    this.to,
    this.modes = const {},
    this.bowIds = const {},
    this.arrowIds = const {},
    this.distances = const {},
    this.faceIds = const {},
    this.bowTypes = const {},
    this.sessionIds = const {},
  });

  final DateTime? from;

  /// Inclusive (todo el día).
  final DateTime? to;
  final Set<ShootingMode> modes;
  final Set<String> bowIds;
  final Set<String> arrowIds;
  final Set<int> distances;
  final Set<String> faceIds;
  final Set<BowType> bowTypes;
  final Set<String> sessionIds;

  static const none = StatsFilter();

  bool get isActive =>
      from != null ||
      to != null ||
      modes.isNotEmpty ||
      bowIds.isNotEmpty ||
      arrowIds.isNotEmpty ||
      distances.isNotEmpty ||
      faceIds.isNotEmpty ||
      bowTypes.isNotEmpty ||
      sessionIds.isNotEmpty;

  /// Nº de criterios activos (para el distintivo del botón).
  int get activeCount => [
    from != null || to != null,
    modes.isNotEmpty,
    bowIds.isNotEmpty,
    arrowIds.isNotEmpty,
    distances.isNotEmpty,
    faceIds.isNotEmpty,
    bowTypes.isNotEmpty,
    sessionIds.isNotEmpty,
  ].where((b) => b).length;

  StatsFilter copyWith({
    Object? from = _keep,
    Object? to = _keep,
    Set<ShootingMode>? modes,
    Set<String>? bowIds,
    Set<String>? arrowIds,
    Set<int>? distances,
    Set<String>? faceIds,
    Set<BowType>? bowTypes,
    Set<String>? sessionIds,
  }) => StatsFilter(
    from: identical(from, _keep) ? this.from : from as DateTime?,
    to: identical(to, _keep) ? this.to : to as DateTime?,
    modes: modes ?? this.modes,
    bowIds: bowIds ?? this.bowIds,
    arrowIds: arrowIds ?? this.arrowIds,
    distances: distances ?? this.distances,
    faceIds: faceIds ?? this.faceIds,
    bowTypes: bowTypes ?? this.bowTypes,
    sessionIds: sessionIds ?? this.sessionIds,
  );

  static const _keep = Object();

  bool matchesSession(ArcherySession s) {
    if (from != null && s.date.isBefore(_day(from!))) return false;
    if (to != null &&
        !s.date.isBefore(_day(to!).add(const Duration(days: 1)))) {
      return false;
    }
    if (modes.isNotEmpty && !modes.contains(s.mode)) return false;
    if (bowTypes.isNotEmpty && !bowTypes.contains(s.bow)) return false;
    if (sessionIds.isNotEmpty && !sessionIds.contains(s.id)) return false;
    if (bowIds.isNotEmpty && !bowIds.contains(s.bowProfile?.id ?? noProfile)) {
      return false;
    }
    if (arrowIds.isNotEmpty &&
        !arrowIds.contains(s.arrowProfile?.id ?? noProfile)) {
      return false;
    }
    return true;
  }

  bool matchesRound(SessionRound r) =>
      (distances.isEmpty || distances.contains(r.spec.distanceM)) &&
      (faceIds.isEmpty || faceIds.contains(r.spec.face.id));

  /// Tandas (con flechas) que cumplen todos los criterios.
  List<RoundSample> apply(Iterable<ArcherySession> sessions) => [
    for (final s in sessions)
      if (matchesSession(s))
        for (final x in samplesOf([s]))
          if (matchesRound(x.round)) x,
  ];

  /// Marcador para «sin perfil» en [bowIds] / [arrowIds].
  static const noProfile = '';

  static DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);
}
