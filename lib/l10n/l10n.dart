import 'package:material_ui/material_ui.dart';

import '../domain/match/opponent.dart';
import '../domain/round_templates.dart';
import '../domain/session_models.dart';
import '../domain/target_faces.dart';
import 'gen/app_localizations.dart';

export 'gen/app_localizations.dart';

/// Idiomas de la app. El primero es el de respaldo si el del sistema no está.
const supportedLocales = [Locale('en'), Locale('es')];

/// Delegados de traducción: los de la app y los de Material, Cupertino y
/// widgets (de material_ui, no los de flutter_localizations, que son otra
/// clase con el mismo nombre).
const localizationsDelegates = <LocalizationsDelegate<dynamic>>[
  AppLocalizations.delegate,
  ...GlobalMaterialLocalizations.delegates,
];

extension L10nX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);

  /// Etiqueta BCP-47 del idioma activo, para `intl` (fechas y números).
  String get localeTag => Localizations.localeOf(this).toLanguageTag();
}

/// Nombres visibles de los conceptos del dominio. El dominio no conoce
/// idiomas: solo identificadores.
extension DomainLabels on AppLocalizations {
  String mode(ShootingMode m) => switch (m) {
    ShootingMode.competition => modeCompetition,
    ShootingMode.training => modeTraining,
    ShootingMode.arrowSelection => modeArrowSelection,
  };

  String bowType(BowType b) => switch (b) {
    BowType.recurve => bowRecurve,
    BowType.compound => bowCompound,
    BowType.barebow => bowBarebow,
  };

  String face(TargetFace f) => switch (f.id) {
    'wa122' => faceWa122,
    'wa80' => faceWa80,
    'wa80r' => faceWa80r,
    'wa60' => faceWa60,
    'wa40' => faceWa40,
    'wa40t' => faceWa40t,
    _ => f.name,
  };

  String template(RoundTemplate t) => switch (t.id) {
    'r70' => tplR70,
    'c50' => tplC50,
    'b50' => tplB50,
    'i18t' => tplI18t,
    'i18' => tplI18,
    'i25' => tplI25,
    'r1440' => tplR1440,
    _ => t.name,
  };

  String opponent(OpponentLevel o) => switch (o) {
    OpponentLevel.beginner => oppBeginner,
    OpponentLevel.intermediate => oppIntermediate,
    OpponentLevel.advanced => oppAdvanced,
    OpponentLevel.elite => oppElite,
    OpponentLevel.olympic => oppOlympic,
  };

  String matchStyle(MatchStyle s) => switch (s) {
    MatchStyle.sets => matchSets,
    MatchStyle.cumulative => matchCumulative,
  };

  /// Distancias distintas de una sesión: «70 m / 50 m».
  String distances(ArcherySession s) => s.rounds
      .map((r) => commonMeters('${r.spec.distanceM}'))
      .toSet()
      .join(' / ');
}
