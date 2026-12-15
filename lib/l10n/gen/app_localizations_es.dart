// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appName => 'Archery Tracker';

  @override
  String get navHome => 'Inicio';

  @override
  String get navStats => 'Estadísticas';

  @override
  String get navEquipment => 'Equipo';

  @override
  String get navSettings => 'Ajustes';

  @override
  String get commonCancel => 'Cancelar';

  @override
  String get commonDelete => 'Borrar';

  @override
  String get commonSave => 'Guardar';

  @override
  String get commonEdit => 'Editar';

  @override
  String get commonDuplicate => 'Duplicar';

  @override
  String get commonRetry => 'Reintentar';

  @override
  String get commonApply => 'Aplicar';

  @override
  String get commonReset => 'Restablecer';

  @override
  String get commonImport => 'Importar';

  @override
  String get commonUndo => 'Deshacer';

  @override
  String get commonStart => 'Empezar';

  @override
  String get commonDash => '—';

  @override
  String get commonGoHome => 'Ir al inicio';

  @override
  String get commonNotFound => 'Página no encontrada';

  @override
  String get commonLoadError => 'No se pudieron cargar los datos.';

  @override
  String get commonDeleteIrreversible => 'Esta acción no se puede deshacer.';

  @override
  String commonMeters(String value) {
    return '$value m';
  }

  @override
  String commonCentimeters(String value) {
    return '$value cm';
  }

  @override
  String commonArrows(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count flechas',
      one: '1 flecha',
    );
    return '$_temp0';
  }

  @override
  String commonSessions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sesiones',
      one: '1 sesión',
    );
    return '$_temp0';
  }

  @override
  String commonImpacts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count impactos',
      one: '1 impacto',
    );
    return '$_temp0';
  }

  @override
  String get commonIndoor => 'Sala';

  @override
  String get modeCompetition => 'Competición';

  @override
  String get modeTraining => 'Entrenamiento';

  @override
  String get modeArrowSelection => 'Selección de mejores flechas';

  @override
  String get bowRecurve => 'Recurvo';

  @override
  String get bowCompound => 'Compuesto';

  @override
  String get bowBarebow => 'Desnudo';

  @override
  String get faceWa122 => '122 cm';

  @override
  String get faceWa80 => '80 cm';

  @override
  String get faceWa80r => '80 cm reducida (5–10)';

  @override
  String get faceWa60 => '60 cm';

  @override
  String get faceWa40 => '40 cm';

  @override
  String get faceWa40t => '40 cm triple vertical (6–10)';

  @override
  String get tplR70 => 'Ronda 70 m (72 flechas)';

  @override
  String get tplC50 => 'Ronda 50 m compuesto (72 flechas)';

  @override
  String get tplB50 => 'Ronda 50 m desnudo (72 flechas)';

  @override
  String get tplI18t => 'Sala 18 m triple (60 flechas)';

  @override
  String get tplI18 => 'Sala 18 m diana única (60 flechas)';

  @override
  String get tplI25 => 'Sala 25 m (60 flechas)';

  @override
  String get tplR1440 => 'Ronda 1440 (144 flechas)';

  @override
  String get oppBeginner => 'Principiante';

  @override
  String get oppIntermediate => 'Intermedio';

  @override
  String get oppAdvanced => 'Avanzado';

  @override
  String get oppElite => 'Élite';

  @override
  String get oppOlympic => 'Olímpico';

  @override
  String get matchSets => 'Sets';

  @override
  String get matchCumulative => 'Acumulada';

  @override
  String get homeNewSession => 'Nuevo tiro';

  @override
  String get homeInProgress => 'En curso';

  @override
  String get homeRecent => 'Sesiones';

  @override
  String get homeEmptyTitle => 'Todavía no hay sesiones';

  @override
  String get homeEmptyBody =>
      'Registra tu primera sesión para empezar a seguir tus puntuaciones y agrupaciones.';

  @override
  String get homeStatSessions => 'Sesiones';

  @override
  String get homeStatArrows30 => 'Flechas';

  @override
  String get homeStatLast30 => 'Últimos 30 días';

  @override
  String get homeStatAvg30 => 'Media/flecha';

  @override
  String get homeQuickElimination => 'Entrenar eliminatoria';

  @override
  String get homeQuickEliminationHint =>
      'Practica un enfrentamiento contra un rival simulado';

  @override
  String homeSessionProgress(int done, int planned) {
    return '$done/$planned flechas';
  }

  @override
  String get homeDeleteSessionTitle => '¿Borrar sesión?';

  @override
  String get homeDeleteSessionTooltip => 'Borrar sesión';

  @override
  String get homeUntitledScored => 'Tiro conteado';

  @override
  String get settingsAppearance => 'Apariencia';

  @override
  String get settingsTheme => 'Tema';

  @override
  String get settingsThemeSystem => 'Sistema';

  @override
  String get settingsThemeLight => 'Claro';

  @override
  String get settingsThemeDark => 'Oscuro';

  @override
  String get settingsLanguage => 'Idioma';

  @override
  String get settingsLanguageSystem => 'Predeterminado del sistema';

  @override
  String get settingsLanguageSystemHint =>
      'Usa el idioma del dispositivo (inglés si no está disponible)';

  @override
  String get settingsData => 'Datos';

  @override
  String get settingsExport => 'Exportar copia';

  @override
  String get settingsExportHint =>
      'Comparte un archivo JSON con todas las sesiones y perfiles';

  @override
  String get settingsImport => 'Importar copia';

  @override
  String get settingsImportHint => 'Pega una copia JSON exportada antes';

  @override
  String get settingsImportPaste => 'Pega aquí el JSON exportado';

  @override
  String get settingsBackupSubject => 'Copia de Archery Tracker';

  @override
  String get settingsExportDone => 'Copia compartida y copiada al portapapeles';

  @override
  String get settingsExportFailed => 'No se pudo exportar la copia.';

  @override
  String get settingsImportFailed => 'No se pudo importar la copia.';

  @override
  String get settingsImportNothing => 'La copia no tenía sesiones';

  @override
  String settingsImportNew(int count) {
    return '$count nuevas';
  }

  @override
  String settingsImportUpdated(int count) {
    return '$count actualizadas';
  }

  @override
  String settingsImportKept(int count) {
    return '$count ya existían (se conservan las locales)';
  }

  @override
  String settingsImportSkipped(int count) {
    return '$count inválidas omitidas';
  }

  @override
  String get settingsAbout => 'Acerca de';

  @override
  String settingsVersion(String version) {
    return 'Versión $version';
  }

  @override
  String get settingsLicense => 'Licencia PolyForm Strict 1.0.0';

  @override
  String get backupErrTooLarge => 'La copia es demasiado grande.';

  @override
  String get backupErrInvalidJson => 'El texto no es un JSON válido.';

  @override
  String get backupErrNotABackup => 'No es una copia de Archery Tracker.';

  @override
  String get backupErrNewerVersion =>
      'La copia es de una versión más nueva de la app.';

  @override
  String get backupErrTooManySessions => 'La copia tiene demasiadas sesiones.';

  @override
  String get saveArrowFailed =>
      'No se pudo guardar la última flecha. Reintenta.';

  @override
  String equipSpine(String value) {
    return 'spine $value';
  }

  @override
  String equipPointWeight(String value) {
    return 'punta $value gr';
  }

  @override
  String get equipTabBows => 'Arcos';

  @override
  String get equipTabArrows => 'Flechas';

  @override
  String get equipNewBow => 'Nuevo arco';

  @override
  String get equipNewArrows => 'Nuevas flechas';

  @override
  String get equipEditBow => 'Editar arco';

  @override
  String get equipEditArrows => 'Editar flechas';

  @override
  String get equipMoreActions => 'Más acciones';

  @override
  String equipRevision(int n) {
    return 'revisión $n';
  }

  @override
  String equipCopyName(String name) {
    return '$name (copia)';
  }

  @override
  String equipDeleteTitle(String name) {
    return '¿Borrar «$name»?';
  }

  @override
  String get equipDeleteBody =>
      'Las sesiones ya guardadas conservan la configuración que usaron.';

  @override
  String get equipEmptyBowsTitle => 'Aún no hay perfiles de arco';

  @override
  String get equipEmptyBowsBody =>
      'Crea perfiles de arco (fuerza, fistmele…) para comparar qué configuración agrupa mejor.';

  @override
  String get equipEmptyArrowsTitle => 'Aún no hay perfiles de flechas';

  @override
  String get equipEmptyArrowsBody =>
      'Crea perfiles de flechas (spine, peso de punta…) para compararlos y elegir tus mejores flechas.';

  @override
  String get equipBowRevisionNote =>
      'Cambiar la fuerza o el fistmele crea una revisión nueva; las sesiones anteriores conservan los valores antiguos.';

  @override
  String get equipArrowRevisionNote =>
      'Cambiar las especificaciones crea una revisión nueva; las sesiones anteriores conservan las antiguas.';

  @override
  String get equipFieldName => 'Nombre';

  @override
  String get equipFieldDrawWeight => 'Fuerza de las palas (lb)';

  @override
  String get equipFieldBrace => 'Fistmele (cm)';

  @override
  String get equipFieldArrowCount => 'Nº de flechas (numeradas 1…N)';

  @override
  String get equipFieldMaker => 'Fabricante (opcional)';

  @override
  String get equipFieldModel => 'Modelo (opcional)';

  @override
  String get equipFieldSpine => 'Spine';

  @override
  String get equipFieldDiameter => 'Diámetro (mm)';

  @override
  String get equipFieldShaftWeight => 'Peso del asta (gr)';

  @override
  String get equipFieldPointWeight => 'Peso de la punta (gr)';

  @override
  String get equipLabelDrawWeight => 'Fuerza (lb)';

  @override
  String get equipLabelBrace => 'Fistmele (cm)';

  @override
  String get equipLabelDiameter => 'Diámetro (mm)';

  @override
  String get equipLabelShaftWeight => 'Peso del asta (gr)';

  @override
  String get equipLabelPointWeight => 'Punta (gr)';

  @override
  String get equipErrNameRequired => 'Pon un nombre';

  @override
  String get equipErrNameTooLong => 'Nombre demasiado largo';

  @override
  String get equipErrArrowCount => 'Nº de flechas: entre 1 y 99';

  @override
  String equipErrRange(String label, String min, String max) {
    return '$label: valor entre $min y $max';
  }

  @override
  String get rankingTitle => 'Ranking de flechas';

  @override
  String get rankingHowTooltip => 'Cómo se calcula';

  @override
  String get rankingTop6 => 'Top 6 · clasificación';

  @override
  String get rankingTop3 => 'Top 3 · eliminatorias';

  @override
  String rankingGroupHint(String distance) {
    return 'Agrupación a $distance, sin la puntería de cada tanda. Marca las flechas que quieras ver.';
  }

  @override
  String get rankingGroupMapSemantics =>
      'Agrupación de las flechas seleccionadas sobre la diana';

  @override
  String rankingArrowName(int n) {
    return 'Flecha $n';
  }

  @override
  String rankingArrowRanked(int rank, int n) {
    return '#$rank · Flecha $n';
  }

  @override
  String rankingInsufficient(int shots, int min) {
    return 'Datos insuficientes ($shots/$min impactos)';
  }

  @override
  String rankingSigmaRadius(String sigma, String radius) {
    return 'σ $sigma · radio medio $radius';
  }

  @override
  String rankingProvisional(String sigma) {
    return 'Provisional (1 sesión) · σ $sigma';
  }

  @override
  String rankingOffset(String value) {
    return 'desvío del conjunto $value';
  }

  @override
  String get rankingWarnNoImpacts => 'Aún no hay impactos registrados.';

  @override
  String rankingWarnInsufficient(int min, int count) {
    return 'Datos insuficientes: hacen falta al menos 3 flechas con $min o más impactos (hay $count).';
  }

  @override
  String rankingWarnTop6(int min, int count) {
    return 'Datos insuficientes para el Top 6: solo $count flechas tienen $min o más impactos.';
  }

  @override
  String get rankingWarnProvisional =>
      'Hay flechas del Top 6 con datos de una sola sesión (provisional). Repite la selección en otro día para confirmar.';

  @override
  String get rankingMethodTitle => 'Cómo se elige';

  @override
  String rankingMethodBody(int min) {
    return '• Se usan solo las sesiones de selección de mejores flechas de este perfil (misma revisión).\n• Cada impacto se pasa a mrad para poder juntar distancias distintas, y se resta la puntería de cada tanda: se compara la flecha, no el día.\n• Para cada flecha se mide su dispersión σ alrededor de su propio centro: σ = √(Σd² / (2(n−1))). No importa cuánto se desvíe del centro de la diana.\n• Con pocos impactos una σ pequeña puede ser suerte, así que se acerca a la σ media del perfil (más cuanto menos impactos): una flecha con 2 impactos no supera a otra con 10.\n• Solo entran en el ranking flechas con $min o más impactos. Si hay datos de una sola sesión, el resultado es provisional.\n• «Desvío del conjunto» indica si una flecha, aun agrupada, impacta en otro sitio que el resto.';
  }

  @override
  String get rankingMethodOk => 'Entendido';

  @override
  String get elimTitle => 'Eliminatoria';

  @override
  String get elimRestartTooltip => 'Reiniciar';

  @override
  String get elimSetupIntro =>
      'Practica eliminatorias contra un rival simulado. No se guarda ningún registro.';

  @override
  String get elimFormat => 'Formato';

  @override
  String get elimRulesSets =>
      'Recurvo / desnudo: sets de 3 flechas. Set ganado = 2 puntos, empate = 1. Gana quien llega antes a 6. 5-5: flecha de desempate.';

  @override
  String get elimRulesCumulative =>
      'Compuesto: 5 tiradas de 3 flechas (máx. 150). Gana el mayor total. Empate: flecha de desempate.';

  @override
  String get elimOpponentLevel => 'Nivel del rival';

  @override
  String elimOpponentRange(String lo, String hi) {
    return 'Puntuación del rival por tirada de 3 flechas: $lo – $hi';
  }

  @override
  String get elimYou => 'Tú';

  @override
  String get elimOpponent => 'Rival';

  @override
  String elimOpponentWithLevel(String level) {
    return 'Rival · $level';
  }

  @override
  String get elimScoreUnitSets => 'puntos (a 6)';

  @override
  String get elimScoreUnitCumulative => 'total';

  @override
  String elimSetN(int n) {
    return 'Set $n';
  }

  @override
  String elimEndN(int n) {
    return 'Tirada $n';
  }

  @override
  String get elimSetUser => '+2 para ti';

  @override
  String get elimSetOpponent => '+2 rival';

  @override
  String get elimSetDraw => '1 - 1';

  @override
  String get elimWon => '¡Has ganado!';

  @override
  String get elimLost => 'Ha ganado el rival';

  @override
  String get elimRematch => 'Revancha';

  @override
  String get elimShootOffPrompt => 'Desempate: anota tu flecha';

  @override
  String get elimShootOffTitle => 'Flecha de desempate';

  @override
  String get elimShootOffRule =>
      'Gana la flecha de mayor valor; si empatan, la más cercana al centro.';

  @override
  String elimTied(String distance) {
    return 'Empate en valor. La flecha del rival está a $distance del centro.';
  }

  @override
  String get elimYourDistance => 'La tuya está a (cm)';

  @override
  String get elimCompare => 'Comparar';

  @override
  String get elimOrPickCloser => 'o indica directamente cuál está más cerca:';

  @override
  String get elimMine => 'La mía';

  @override
  String get elimOpponents => 'La del rival';

  @override
  String get elimAbandonTitle => '¿Abandonar la eliminatoria?';

  @override
  String get elimAbandonBody => 'Se perderá el marcador actual.';

  @override
  String get elimKeepPlaying => 'Seguir';

  @override
  String get elimAbandon => 'Abandonar';

  @override
  String get statsTitle => 'Estadísticas';

  @override
  String get statsFilters => 'Filtros';

  @override
  String get statsTabGeneral => 'General';

  @override
  String get statsTabEquipment => 'Equipo';

  @override
  String get statsTabTraining => 'Entrenamiento';

  @override
  String get statsTabCompetition => 'Competición';

  @override
  String statsNoFilters(String sessions) {
    return 'Sin filtros · $sessions';
  }

  @override
  String statsFilteredSummary(int shown, int total, String filters) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total sesiones',
      one: '1 sesión',
    );
    return '$shown de $_temp0 · $filters';
  }

  @override
  String statsFilterBow(String name) {
    return 'Arco: $name';
  }

  @override
  String statsFilterArrows(String name) {
    return 'Flechas: $name';
  }

  @override
  String get statsFilterNoProfile => 'sin perfil';

  @override
  String statsFilterFaces(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dianas',
      one: '1 diana',
    );
    return '$_temp0';
  }

  @override
  String get statsEmptyFiltered => 'No hay sesiones con estos filtros.';

  @override
  String get statsEmptyTraining =>
      'No hay sesiones de entrenamiento con estos filtros.';

  @override
  String get statsEmptyCompetition =>
      'No hay sesiones de competición con estos filtros.';

  @override
  String statsGeneralHeadline(String sessions, String impacts) {
    return '$sessions · $impacts con posición';
  }

  @override
  String get statsAvgNone => 'Media de puntos: sin sesiones de competición.';

  @override
  String statsAvgCompetition(String value) {
    return 'Media de puntos (solo competición): $value por flecha';
  }

  @override
  String statsSigma(String value) {
    return 'Dispersión σ: $value';
  }

  @override
  String statsApproxCm(String cm, String distance) {
    return '≈ $cm cm a $distance';
  }

  @override
  String statsAdjustedSigma(String value) {
    return 'Ajustada (entrenamiento sin valores atípicos): $value';
  }

  @override
  String statsConsistency(String value) {
    return 'Consistencia entre sesiones: ±$value mrad';
  }

  @override
  String get statsSigmaHelp =>
      'σ = dispersión radial de los impactos alrededor del centro de cada grupo; menor es mejor. 1 mrad = 1 cm a 10 m.';

  @override
  String get statsDispersionTrend => 'Evolución de la dispersión';

  @override
  String get statsNeedTwoSessionsImpacts =>
      'Hacen falta al menos dos sesiones con impactos.';

  @override
  String statsEquipHelp(int minShots, int minSessions) {
    return 'Se compara la agrupación (σ en mrad, menor = mejor), no la puntuación. Cada barra lleva su intervalo al 80 %; con menos de $minShots impactos o $minSessions sesiones no hay datos suficientes para sacar conclusiones.';
  }

  @override
  String get statsBowProfiles => 'Perfiles de arco';

  @override
  String get statsArrowProfiles => 'Perfiles de flechas';

  @override
  String get statsNoBowSessions => 'Ninguna sesión con perfil de arco.';

  @override
  String get statsNoArrowSessions => 'Ninguna sesión con perfil de flechas.';

  @override
  String get statsPickArrowsHint =>
      'Para elegir tus mejores flechas crea una sesión de «Selección de mejores flechas».';

  @override
  String get statsArrowsToRank => 'Flechas a clasificar';

  @override
  String get statsTightest => 'Más agrupada';

  @override
  String statsOutliersExcluded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count valores atípicos excluidos',
      one: '1 valor atípico excluido',
    );
    return '$_temp0';
  }

  @override
  String statsInsufficient(int minShots, int minSessions) {
    return 'Datos insuficientes para comparar (mínimo $minShots impactos en $minSessions sesiones).';
  }

  @override
  String statsMixedDistances(String distances) {
    return 'Mezcla distancias ($distances m); se compara en mrad.';
  }

  @override
  String statsClearDifference(String a, String b) {
    return 'La diferencia entre «$a» y «$b» es clara (los intervalos no se solapan).';
  }

  @override
  String statsNoClearDifference(String a, String b) {
    return 'Sin diferencia clara entre «$a» y «$b»: los intervalos se solapan.';
  }

  @override
  String statsRawGrouping(String value) {
    return 'Agrupación bruta: $value';
  }

  @override
  String statsAdjustedGrouping(String value) {
    return 'Agrupación ajustada: $value';
  }

  @override
  String statsOutliersExcludedOf(int excluded, int total, String percent) {
    return 'Valores atípicos excluidos: $excluded de $total ($percent)';
  }

  @override
  String statsConsistencyBoth(String raw, String adjusted) {
    return 'Consistencia entre sesiones: bruta ±$raw · ajustada ±$adjusted mrad';
  }

  @override
  String get statsOutlierHelp =>
      'Valores atípicos: impactos inusualmente lejos del centro de su propio grupo (MAD, z > 3,5; solo con 8 o más impactos). Nunca se borran: los datos originales siguen disponibles y los atípicos se ven huecos en cada sesión.';

  @override
  String get statsRawVsAdjusted => 'Bruta frente a ajustada por sesión';

  @override
  String get statsNeedTwoSessions => 'Hacen falta al menos dos sesiones.';

  @override
  String get statsSeriesRaw => 'Bruta';

  @override
  String get statsSeriesAdjusted => 'Ajustada';

  @override
  String statsAvgPerArrow(String value) {
    return 'Media por flecha: $value';
  }

  @override
  String statsAvgPerEnd(String value) {
    return 'Media por tirada: $value';
  }

  @override
  String statsBestTotal(int best, String average, int complete) {
    String _temp0 = intl.Intl.pluralLogic(
      complete,
      locale: localeName,
      other: '$complete completas',
      one: '1 completa',
    );
    return 'Mejor total: $best · total medio: $average ($_temp0)';
  }

  @override
  String get statsCompHelp =>
      'Solo sesiones de competición. Los totales comparan únicamente sesiones terminadas; los atípicos nunca se excluyen aquí.';

  @override
  String get statsAvgPerArrowTitle => 'Media por flecha';

  @override
  String get statsHistory => 'Historial';

  @override
  String statsHistoryItem(String arrows, String average) {
    return '$arrows · media $average';
  }

  @override
  String get statsIncomplete => 'incompleta';

  @override
  String get filterTitle => 'Filtros';

  @override
  String get filterDates => 'Fechas';

  @override
  String get filterFrom => 'Desde';

  @override
  String get filterTo => 'Hasta';

  @override
  String filterRange(String from, String to) {
    return '$from – $to';
  }

  @override
  String get filterClearDates => 'Quitar fechas';

  @override
  String get filterMode => 'Modo';

  @override
  String get filterBowType => 'Tipo de arco';

  @override
  String get filterBowProfile => 'Perfil de arco';

  @override
  String get filterArrowProfile => 'Perfil de flechas';

  @override
  String get filterNoProfile => 'Sin perfil';

  @override
  String get filterDistance => 'Distancia';

  @override
  String get filterFace => 'Diana';

  @override
  String get filterSessions => 'Sesiones concretas';

  @override
  String filterSessionsCount(int count) {
    return 'Sesiones concretas ($count)';
  }

  @override
  String get detailTitle => 'Detalle de sesión';

  @override
  String get detailNotFound => 'Sesión no encontrada';

  @override
  String get detailResume => 'Retomar sesión';

  @override
  String get detailAverage => 'Media';

  @override
  String get detailMisses => 'Fallos';

  @override
  String get detailDistribution => 'Distribución';

  @override
  String detailRoundTitle(int index, String distance, String face) {
    return 'Tanda $index · $distance · $face';
  }

  @override
  String detailRoundSummary(int total, int max, String average) {
    return '$total/$max · media $average';
  }

  @override
  String detailBestEnd(int value) {
    return 'mejor tirada $value';
  }

  @override
  String detailWorstEnd(int value) {
    return 'peor $value';
  }

  @override
  String detailGroupSummary(int count, String spread, String bias) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count flechas',
      one: '1 flecha',
    );
    return 'Agrupación ($_temp0 con posición): dispersión media $spread cm · centro a $bias cm del centro de la diana.';
  }

  @override
  String get shareMenuTooltip => 'Compartir o copiar';

  @override
  String get shareWhatsapp => 'Compartir (WhatsApp)';

  @override
  String get shareDiscord => 'Compartir (Discord)';

  @override
  String get shareCopyWhatsapp => 'Copiar para WhatsApp';

  @override
  String get shareCopyDiscord => 'Copiar para Discord';

  @override
  String get shareCopiedWhatsapp => 'Copiado para WhatsApp';

  @override
  String get shareCopiedDiscord => 'Copiado para Discord';

  @override
  String get shareFailed => 'No se pudo compartir. Inténtalo de nuevo.';

  @override
  String shareTotal(int total, int max) {
    return 'Total: $total/$max';
  }

  @override
  String shareAverage(String average, String arrows) {
    return 'Media por flecha: $average ($arrows)';
  }

  @override
  String shareTensMisses(int tens, int xs, int misses) {
    return '10+X: $tens · X: $xs · Fallos: $misses';
  }

  @override
  String get shareByRound => 'Por tanda';

  @override
  String shareRoundLine(
    int index,
    String distance,
    String face,
    int total,
    int max,
    String average,
  ) {
    return '$index. $distance · $face: $total/$max (media $average)';
  }

  @override
  String shareBestWorst(int best, int worst) {
    return '⬆️ Mejor tirada: $best · ⬇️ Peor: $worst';
  }

  @override
  String get shareGrouping => 'Agrupación';

  @override
  String shareGroupRound(int index) {
    return 'Tanda $index: ';
  }

  @override
  String shareGroupLine(int count, String spread, String bias) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count flechas',
      one: '1 flecha',
    );
    return '$_temp0 · dispersión media $spread cm · centro $bias';
  }

  @override
  String get shareCentered => 'centrado';

  @override
  String shareOffCenter(String distance, String direction) {
    return '$distance cm hacia $direction';
  }

  @override
  String get shareDirUp => 'arriba';

  @override
  String get shareDirDown => 'abajo';

  @override
  String get shareDirLeft => 'izquierda';

  @override
  String get shareDirRight => 'derecha';

  @override
  String unscoredImpactsRecorded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count impactos registrados',
      one: '1 impacto registrado',
    );
    return '$_temp0';
  }

  @override
  String get unscoredMarkOutliers => 'Marcar valores atípicos';

  @override
  String get unscoredMarkOutliersHint =>
      'Los valores atípicos se dibujan huecos y no cuentan en las cifras ajustadas. Nunca se borran.';

  @override
  String unscoredSigmaAll(String value) {
    return 'Dispersión σ: $value (todos los impactos)';
  }

  @override
  String get unscoredSigmaTitle => 'Dispersión σ (1 mrad = 1 cm a 10 m)';

  @override
  String unscoredRaw(String value) {
    return 'Bruta (todos los impactos): $value';
  }

  @override
  String unscoredAdjusted(String value) {
    return 'Ajustada (sin valores atípicos): $value';
  }

  @override
  String unscoredExcluded(int excluded, int total, String percent) {
    return 'Excluidos: $excluded de $total ($percent)';
  }

  @override
  String unscoredMapStats(String radius, String sigma, String offset) {
    return 'Radio medio $radius cm · σ $sigma cm · centro a $offset cm de la diana';
  }

  @override
  String unscoredTooFew(int min) {
    return 'Menos de $min impactos: no se excluye ninguno.';
  }

  @override
  String unscoredOutliersExcluded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count valores atípicos excluidos de las cifras ajustadas',
      one: '1 valor atípico excluido de las cifras ajustadas',
    );
    return '$_temp0';
  }

  @override
  String get unscoredLegendOutlier =>
      'Anillo hueco = valor atípico (excluido de las cifras ajustadas)';

  @override
  String get setupTitleScored => 'Nuevo tiro conteado';

  @override
  String setupTitleMode(String mode) {
    return 'Nuevo tiro: $mode';
  }

  @override
  String get setupTemplateLabel => 'Plantilla rápida';

  @override
  String get setupTemplateCustom => 'Personalizada';

  @override
  String get setupNameLabel => 'Nombre (opcional)';

  @override
  String get setupModeLabel => 'Modo';

  @override
  String get setupModeShortCompetition => 'Competición';

  @override
  String get setupModeShortTraining => 'Entreno';

  @override
  String get setupModeShortArrowSelection => 'Flechas';

  @override
  String get setupModeHintCompetition =>
      'Con puntuación. Cuenta para tus resultados.';

  @override
  String get setupModeHintTraining =>
      'Solo se registra dónde impacta cada flecha; se analiza la agrupación sin puntuar.';

  @override
  String get setupModeHintArrowSelection =>
      'Sin puntuar: registra el número de cada flecha y su impacto para elegir tus mejores flechas.';

  @override
  String get setupBowProfileOptional => 'Perfil de arco (opcional)';

  @override
  String get setupArrowProfileOptional => 'Perfil de flechas (opcional)';

  @override
  String get setupArrowProfileRequired => 'Perfil de flechas (obligatorio)';

  @override
  String get setupNoProfile => 'Sin perfil';

  @override
  String get setupCreateProfiles => 'Crear perfiles de equipo';

  @override
  String get setupBowTypeLabel => 'Tipo de arco';

  @override
  String get setupIndoorTitle => 'Sala';

  @override
  String get setupIndoorHintCompound =>
      'Compuesto en sala: solo puntúa 10 el 10 interior (X)';

  @override
  String get setupIndoorHintDefault => 'Tiro en recinto cubierto (18 / 25 m)';

  @override
  String setupRoundsSummary(int rounds, String arrows) {
    return 'Tandas ($rounds) · $arrows';
  }

  @override
  String get setupAddRound => 'Añadir tanda';

  @override
  String get setupRemoveRound => 'Quitar tanda';

  @override
  String setupRoundTitle(int n) {
    return 'Tanda $n';
  }

  @override
  String get setupFaceLabel => 'Diana';

  @override
  String get setupDistanceLabel => 'Distancia';

  @override
  String setupDistanceOfficial(String distance) {
    return '$distance  (oficial)';
  }

  @override
  String get setupEndsLabel => 'Tiradas';

  @override
  String get setupArrowsPerEndLabel => 'Flechas/tirada';

  @override
  String get setupDecrease => 'Disminuir';

  @override
  String get setupIncrease => 'Aumentar';

  @override
  String get setupStart => 'Empezar';

  @override
  String get setupErrIndoorTooFar =>
      'Sala solo es válida con distancias de 25 m o menos.';

  @override
  String get setupErrCompoundTriple =>
      'Con diana triple en compuesto activa «Sala» (10 interior).';

  @override
  String get setupErrPickArrows =>
      'Elige el perfil de flechas que vas a numerar.';

  @override
  String get setupErrCreateFailed => 'No se pudo crear la sesión.';

  @override
  String get scoringLoadFailed => 'No se pudo cargar la sesión';

  @override
  String get scoringNotFound => 'Sesión no encontrada';

  @override
  String get scoringUndoTooltip => 'Deshacer última flecha';

  @override
  String get scoringEntryKeypad => 'Numérica';

  @override
  String get scoringEntryPosition => 'Posición';

  @override
  String scoringRoundHeader(int n, String distance, String face) {
    return 'Tanda $n · $distance · $face';
  }

  @override
  String get scoringAverage => 'media';

  @override
  String scoringTotalsSub(int max, int done, int planned) {
    return 'de $max · $done/$planned flechas';
  }

  @override
  String get scoringCompoundIndoorNote =>
      'Compuesto en sala: solo puntúa 10 el 10 interior';

  @override
  String scoringImpactsProgress(int done, int planned) {
    return '$done/$planned impactos';
  }

  @override
  String scoringModeUnscored(String mode) {
    return '$mode · sin puntuar';
  }

  @override
  String scoringModeWithProfile(String mode, String profile) {
    return '$mode · $profile';
  }

  @override
  String get scoringMeanRadius => 'radio medio';

  @override
  String scoringMeanRadiusOutliers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count atípicos',
      one: '1 atípico',
    );
    return 'radio medio · $_temp0';
  }

  @override
  String scoringCompletedScored(int total, int max) {
    return 'Sesión completada: $total/$max';
  }

  @override
  String scoringCompletedUnscored(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count impactos',
      one: '1 impacto',
    );
    return 'Sesión completada: $_temp0';
  }

  @override
  String get scoringViewRanking => 'Ver ranking de flechas';

  @override
  String get scoringViewSummary => 'Ver resumen y compartir';

  @override
  String get entryTapPrompt => 'Toca la diana donde se clavó la flecha';

  @override
  String get entryComputed => 'Calculado';

  @override
  String entryCorrected(String value) {
    return 'Corregido (era $value)';
  }

  @override
  String get entryConfirm => 'Confirmar';

  @override
  String get entryConfirmImpact => 'Confirmar impacto';

  @override
  String entryConfirmArrow(int n) {
    return 'Confirmar flecha $n';
  }

  @override
  String get entryPickArrowNumber => 'Elige el número de la flecha';

  @override
  String targetSpot(int n) {
    return 'Spot $n';
  }

  @override
  String targetSemantics(String face) {
    return 'Diana de $face. Toca donde se clavó la flecha.';
  }

  @override
  String get targetImpactMapEmpty =>
      'Mapa de impactos sin flechas con posición';

  @override
  String targetImpactMapSummary(String arrows, String radius) {
    return 'Mapa de impactos: $arrows, dispersión media $radius centímetros';
  }

  @override
  String get keypadMiss => 'Fallo';

  @override
  String get keypadInnerTen => '10 interior';
}
