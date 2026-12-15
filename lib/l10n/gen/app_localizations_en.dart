// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Archery Tracker';

  @override
  String get navHome => 'Home';

  @override
  String get navStats => 'Statistics';

  @override
  String get navEquipment => 'Equipment';

  @override
  String get navSettings => 'Settings';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonSave => 'Save';

  @override
  String get commonEdit => 'Edit';

  @override
  String get commonDuplicate => 'Duplicate';

  @override
  String get commonRetry => 'Try again';

  @override
  String get commonApply => 'Apply';

  @override
  String get commonReset => 'Reset';

  @override
  String get commonImport => 'Import';

  @override
  String get commonUndo => 'Undo';

  @override
  String get commonStart => 'Start';

  @override
  String get commonDash => '—';

  @override
  String get commonGoHome => 'Go to home';

  @override
  String get commonNotFound => 'Page not found';

  @override
  String get commonLoadError => 'Couldn\'t load the data.';

  @override
  String get commonDeleteIrreversible => 'This action can\'t be undone.';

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
      other: '$count arrows',
      one: '1 arrow',
    );
    return '$_temp0';
  }

  @override
  String commonSessions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sessions',
      one: '1 session',
    );
    return '$_temp0';
  }

  @override
  String commonImpacts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count impacts',
      one: '1 impact',
    );
    return '$_temp0';
  }

  @override
  String get commonIndoor => 'Indoor';

  @override
  String get modeCompetition => 'Competition';

  @override
  String get modeTraining => 'Training';

  @override
  String get modeArrowSelection => 'Best arrow selection';

  @override
  String get bowRecurve => 'Recurve';

  @override
  String get bowCompound => 'Compound';

  @override
  String get bowBarebow => 'Barebow';

  @override
  String get faceWa122 => '122 cm';

  @override
  String get faceWa80 => '80 cm';

  @override
  String get faceWa80r => '80 cm reduced (5–10)';

  @override
  String get faceWa60 => '60 cm';

  @override
  String get faceWa40 => '40 cm';

  @override
  String get faceWa40t => '40 cm vertical triple (6–10)';

  @override
  String get tplR70 => '70 m round (72 arrows)';

  @override
  String get tplC50 => '50 m compound round (72 arrows)';

  @override
  String get tplB50 => '50 m barebow round (72 arrows)';

  @override
  String get tplI18t => 'Indoor 18 m triple (60 arrows)';

  @override
  String get tplI18 => 'Indoor 18 m single face (60 arrows)';

  @override
  String get tplI25 => 'Indoor 25 m (60 arrows)';

  @override
  String get tplR1440 => '1440 round (144 arrows)';

  @override
  String get oppBeginner => 'Beginner';

  @override
  String get oppIntermediate => 'Intermediate';

  @override
  String get oppAdvanced => 'Advanced';

  @override
  String get oppElite => 'Elite';

  @override
  String get oppOlympic => 'Olympic';

  @override
  String get matchSets => 'Sets';

  @override
  String get matchCumulative => 'Cumulative';

  @override
  String get homeNewSession => 'New session';

  @override
  String get homeInProgress => 'In progress';

  @override
  String get homeRecent => 'Sessions';

  @override
  String get homeEmptyTitle => 'No sessions yet';

  @override
  String get homeEmptyBody =>
      'Record your first session to start tracking your scores and groups.';

  @override
  String get homeStatSessions => 'Sessions';

  @override
  String get homeStatArrows30 => 'Arrows';

  @override
  String get homeStatLast30 => 'Last 30 days';

  @override
  String get homeStatAvg30 => 'Avg/arrow';

  @override
  String get homeQuickElimination => 'Elimination match';

  @override
  String get homeQuickEliminationHint =>
      'Practice a head-to-head match against a simulated opponent';

  @override
  String homeSessionProgress(int done, int planned) {
    return '$done/$planned arrows';
  }

  @override
  String get homeDeleteSessionTitle => 'Delete session?';

  @override
  String get homeDeleteSessionTooltip => 'Delete session';

  @override
  String get homeUntitledScored => 'Scored session';

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get settingsThemeSystem => 'System';

  @override
  String get settingsThemeLight => 'Light';

  @override
  String get settingsThemeDark => 'Dark';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsLanguageSystem => 'System default';

  @override
  String get settingsLanguageSystemHint =>
      'Uses your device language (English if not supported)';

  @override
  String get settingsData => 'Data';

  @override
  String get settingsExport => 'Export backup';

  @override
  String get settingsExportHint =>
      'Share a JSON file with all sessions and profiles';

  @override
  String get settingsImport => 'Import backup';

  @override
  String get settingsImportHint => 'Paste a previously exported JSON backup';

  @override
  String get settingsImportPaste => 'Paste the exported JSON here';

  @override
  String get settingsBackupSubject => 'Archery Tracker backup';

  @override
  String get settingsExportDone => 'Backup shared and copied to the clipboard';

  @override
  String get settingsExportFailed => 'Couldn\'t export the backup.';

  @override
  String get settingsImportFailed => 'Couldn\'t import the backup.';

  @override
  String get settingsImportNothing => 'The backup had no sessions';

  @override
  String settingsImportNew(int count) {
    return '$count new';
  }

  @override
  String settingsImportUpdated(int count) {
    return '$count updated';
  }

  @override
  String settingsImportKept(int count) {
    return '$count already existed (local copies kept)';
  }

  @override
  String settingsImportSkipped(int count) {
    return '$count invalid sessions skipped';
  }

  @override
  String get settingsAbout => 'About';

  @override
  String settingsVersion(String version) {
    return 'Version $version';
  }

  @override
  String get settingsLicense => 'Licensed under PolyForm Strict 1.0.0';

  @override
  String get backupErrTooLarge => 'The backup is too large.';

  @override
  String get backupErrInvalidJson => 'The text is not valid JSON.';

  @override
  String get backupErrNotABackup => 'This is not an Archery Tracker backup.';

  @override
  String get backupErrNewerVersion =>
      'The backup was made with a newer version of the app.';

  @override
  String get backupErrTooManySessions => 'The backup has too many sessions.';

  @override
  String get saveArrowFailed => 'Couldn\'t save the last arrow. Try again.';

  @override
  String equipSpine(String value) {
    return 'spine $value';
  }

  @override
  String equipPointWeight(String value) {
    return 'point $value gr';
  }

  @override
  String get equipTabBows => 'Bows';

  @override
  String get equipTabArrows => 'Arrows';

  @override
  String get equipNewBow => 'New bow';

  @override
  String get equipNewArrows => 'New arrows';

  @override
  String get equipEditBow => 'Edit bow';

  @override
  String get equipEditArrows => 'Edit arrows';

  @override
  String get equipMoreActions => 'More actions';

  @override
  String equipRevision(int n) {
    return 'revision $n';
  }

  @override
  String equipCopyName(String name) {
    return '$name (copy)';
  }

  @override
  String equipDeleteTitle(String name) {
    return 'Delete “$name”?';
  }

  @override
  String get equipDeleteBody => 'Saved sessions keep the setup they used.';

  @override
  String get equipEmptyBowsTitle => 'No bow profiles yet';

  @override
  String get equipEmptyBowsBody =>
      'Create bow profiles (draw weight, brace height…) to compare which setup groups best.';

  @override
  String get equipEmptyArrowsTitle => 'No arrow profiles yet';

  @override
  String get equipEmptyArrowsBody =>
      'Create arrow profiles (spine, point weight…) to compare them and pick your best arrows.';

  @override
  String get equipBowRevisionNote =>
      'Changing the draw weight or brace height creates a new revision; earlier sessions keep the old values.';

  @override
  String get equipArrowRevisionNote =>
      'Changing the specifications creates a new revision; earlier sessions keep the old ones.';

  @override
  String get equipFieldName => 'Name';

  @override
  String get equipFieldDrawWeight => 'Limb draw weight (lb)';

  @override
  String get equipFieldBrace => 'Brace height (cm)';

  @override
  String get equipFieldArrowCount => 'Number of arrows (numbered 1…N)';

  @override
  String get equipFieldMaker => 'Maker (optional)';

  @override
  String get equipFieldModel => 'Model (optional)';

  @override
  String get equipFieldSpine => 'Spine';

  @override
  String get equipFieldDiameter => 'Diameter (mm)';

  @override
  String get equipFieldShaftWeight => 'Shaft weight (gr)';

  @override
  String get equipFieldPointWeight => 'Point weight (gr)';

  @override
  String get equipLabelDrawWeight => 'Draw weight (lb)';

  @override
  String get equipLabelBrace => 'Brace height (cm)';

  @override
  String get equipLabelDiameter => 'Diameter (mm)';

  @override
  String get equipLabelShaftWeight => 'Shaft weight (gr)';

  @override
  String get equipLabelPointWeight => 'Point (gr)';

  @override
  String get equipErrNameRequired => 'Enter a name';

  @override
  String get equipErrNameTooLong => 'Name is too long';

  @override
  String get equipErrArrowCount => 'Number of arrows: between 1 and 99';

  @override
  String equipErrRange(String label, String min, String max) {
    return '$label: value between $min and $max';
  }

  @override
  String get rankingTitle => 'Arrow ranking';

  @override
  String get rankingHowTooltip => 'How it\'s calculated';

  @override
  String get rankingTop6 => 'Top 6 · qualification';

  @override
  String get rankingTop3 => 'Top 3 · eliminations';

  @override
  String rankingGroupHint(String distance) {
    return 'Grouping at $distance, without each round\'s aim offset. Tick the arrows you want to see.';
  }

  @override
  String get rankingGroupMapSemantics =>
      'Grouping of the selected arrows on the target';

  @override
  String rankingArrowName(int n) {
    return 'Arrow $n';
  }

  @override
  String rankingArrowRanked(int rank, int n) {
    return '#$rank · Arrow $n';
  }

  @override
  String rankingInsufficient(int shots, int min) {
    return 'Insufficient data ($shots/$min impacts)';
  }

  @override
  String rankingSigmaRadius(String sigma, String radius) {
    return 'σ $sigma · mean radius $radius';
  }

  @override
  String rankingProvisional(String sigma) {
    return 'Provisional (1 session) · σ $sigma';
  }

  @override
  String rankingOffset(String value) {
    return 'group offset $value';
  }

  @override
  String get rankingWarnNoImpacts => 'No impacts recorded yet.';

  @override
  String rankingWarnInsufficient(int min, int count) {
    return 'Insufficient data: at least 3 arrows with $min or more impacts are needed (there are $count).';
  }

  @override
  String rankingWarnTop6(int min, int count) {
    return 'Insufficient data for the Top 6: only $count arrows have $min or more impacts.';
  }

  @override
  String get rankingWarnProvisional =>
      'Some Top 6 arrows only have data from one session (provisional). Repeat the selection on another day to confirm.';

  @override
  String get rankingMethodTitle => 'How arrows are chosen';

  @override
  String rankingMethodBody(int min) {
    return '• Only the best-arrow-selection sessions of this profile (same revision) are used.\n• Each impact is converted to mrad so different distances can be combined, and each round\'s aim offset is subtracted: the arrow is compared, not the day.\n• For each arrow, its dispersion σ around its own center is measured: σ = √(Σd² / (2(n−1))). How far it lands from the target center does not matter.\n• With few impacts a small σ can be luck, so it is pulled toward the profile\'s mean σ (more the fewer impacts there are): an arrow with 2 impacts does not beat one with 10.\n• Only arrows with $min or more impacts enter the ranking. If the data comes from a single session, the result is provisional.\n• “Group offset” shows whether an arrow, even if tightly grouped, lands in a different place than the rest.';
  }

  @override
  String get rankingMethodOk => 'Got it';

  @override
  String get elimTitle => 'Elimination match';

  @override
  String get elimRestartTooltip => 'Restart';

  @override
  String get elimSetupIntro =>
      'Practice elimination matches against a simulated opponent. Nothing is saved.';

  @override
  String get elimFormat => 'Format';

  @override
  String get elimRulesSets =>
      'Recurve / barebow: sets of 3 arrows. Set won = 2 points, tie = 1. First to 6 wins. At 5-5: shoot-off arrow.';

  @override
  String get elimRulesCumulative =>
      'Compound: 5 ends of 3 arrows (max. 150). Highest total wins. Tie: shoot-off arrow.';

  @override
  String get elimOpponentLevel => 'Opponent level';

  @override
  String elimOpponentRange(String lo, String hi) {
    return 'Opponent\'s score per 3-arrow end: $lo – $hi';
  }

  @override
  String get elimYou => 'You';

  @override
  String get elimOpponent => 'Opponent';

  @override
  String elimOpponentWithLevel(String level) {
    return 'Opponent · $level';
  }

  @override
  String get elimScoreUnitSets => 'points (to 6)';

  @override
  String get elimScoreUnitCumulative => 'total';

  @override
  String elimSetN(int n) {
    return 'Set $n';
  }

  @override
  String elimEndN(int n) {
    return 'End $n';
  }

  @override
  String get elimSetUser => '+2 for you';

  @override
  String get elimSetOpponent => '+2 to opponent';

  @override
  String get elimSetDraw => '1 - 1';

  @override
  String get elimWon => 'You won!';

  @override
  String get elimLost => 'The opponent won';

  @override
  String get elimRematch => 'Rematch';

  @override
  String get elimShootOffPrompt => 'Shoot-off: score your arrow';

  @override
  String get elimShootOffTitle => 'Shoot-off arrow';

  @override
  String get elimShootOffRule =>
      'The higher-value arrow wins; if tied, the one closer to the center.';

  @override
  String elimTied(String distance) {
    return 'Tied on value. The opponent\'s arrow is $distance from the center.';
  }

  @override
  String get elimYourDistance => 'Yours is at (cm)';

  @override
  String get elimCompare => 'Compare';

  @override
  String get elimOrPickCloser => 'or tell which one is closer:';

  @override
  String get elimMine => 'Mine';

  @override
  String get elimOpponents => 'The opponent\'s';

  @override
  String get elimAbandonTitle => 'Abandon the match?';

  @override
  String get elimAbandonBody => 'The current score will be lost.';

  @override
  String get elimKeepPlaying => 'Keep playing';

  @override
  String get elimAbandon => 'Abandon';

  @override
  String get statsTitle => 'Statistics';

  @override
  String get statsFilters => 'Filters';

  @override
  String get statsTabGeneral => 'General';

  @override
  String get statsTabEquipment => 'Equipment';

  @override
  String get statsTabTraining => 'Training';

  @override
  String get statsTabCompetition => 'Competition';

  @override
  String statsNoFilters(String sessions) {
    return 'No filters · $sessions';
  }

  @override
  String statsFilteredSummary(int shown, int total, String filters) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total sessions',
      one: '1 session',
    );
    return '$shown of $_temp0 · $filters';
  }

  @override
  String statsFilterBow(String name) {
    return 'Bow: $name';
  }

  @override
  String statsFilterArrows(String name) {
    return 'Arrows: $name';
  }

  @override
  String get statsFilterNoProfile => 'no profile';

  @override
  String statsFilterFaces(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count target faces',
      one: '1 target face',
    );
    return '$_temp0';
  }

  @override
  String get statsEmptyFiltered => 'No sessions match these filters.';

  @override
  String get statsEmptyTraining => 'No training sessions match these filters.';

  @override
  String get statsEmptyCompetition =>
      'No competition sessions match these filters.';

  @override
  String statsGeneralHeadline(String sessions, String impacts) {
    return '$sessions · $impacts with position';
  }

  @override
  String get statsAvgNone => 'Average score: no competition sessions.';

  @override
  String statsAvgCompetition(String value) {
    return 'Average score (competition only): $value per arrow';
  }

  @override
  String statsSigma(String value) {
    return 'Dispersion σ: $value';
  }

  @override
  String statsApproxCm(String cm, String distance) {
    return '≈ $cm cm at $distance';
  }

  @override
  String statsAdjustedSigma(String value) {
    return 'Adjusted (training without outliers): $value';
  }

  @override
  String statsConsistency(String value) {
    return 'Consistency between sessions: ±$value mrad';
  }

  @override
  String get statsSigmaHelp =>
      'σ = radial dispersion of the impacts around the center of each group; lower is better. 1 mrad = 1 cm at 10 m.';

  @override
  String get statsDispersionTrend => 'Dispersion over time';

  @override
  String get statsNeedTwoSessionsImpacts =>
      'At least two sessions with impacts are needed.';

  @override
  String statsEquipHelp(int minShots, int minSessions) {
    return 'Grouping is compared (σ in mrad, lower = better), not score. Each bar shows its 80 % interval; with fewer than $minShots impacts or $minSessions sessions there isn\'t enough data to draw conclusions.';
  }

  @override
  String get statsBowProfiles => 'Bow profiles';

  @override
  String get statsArrowProfiles => 'Arrow profiles';

  @override
  String get statsNoBowSessions => 'No sessions with a bow profile.';

  @override
  String get statsNoArrowSessions => 'No sessions with an arrow profile.';

  @override
  String get statsPickArrowsHint =>
      'To pick your best arrows, create a “Best arrow selection” session.';

  @override
  String get statsArrowsToRank => 'Arrows to rank';

  @override
  String get statsTightest => 'Tightest group';

  @override
  String statsOutliersExcluded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count outliers excluded',
      one: '1 outlier excluded',
    );
    return '$_temp0';
  }

  @override
  String statsInsufficient(int minShots, int minSessions) {
    return 'Not enough data to compare (minimum $minShots impacts in $minSessions sessions).';
  }

  @override
  String statsMixedDistances(String distances) {
    return 'Mixes distances ($distances m); compared in mrad.';
  }

  @override
  String statsClearDifference(String a, String b) {
    return 'The difference between “$a” and “$b” is clear (the intervals don\'t overlap).';
  }

  @override
  String statsNoClearDifference(String a, String b) {
    return 'No clear difference between “$a” and “$b”: the intervals overlap.';
  }

  @override
  String statsRawGrouping(String value) {
    return 'Raw grouping: $value';
  }

  @override
  String statsAdjustedGrouping(String value) {
    return 'Adjusted grouping: $value';
  }

  @override
  String statsOutliersExcludedOf(int excluded, int total, String percent) {
    return 'Outliers excluded: $excluded of $total ($percent)';
  }

  @override
  String statsConsistencyBoth(String raw, String adjusted) {
    return 'Consistency between sessions: raw ±$raw · adjusted ±$adjusted mrad';
  }

  @override
  String get statsOutlierHelp =>
      'Outliers: impacts unusually far from the center of their own group (MAD, z > 3.5; only with 8 or more impacts). They are never deleted: the original data stays available and outliers are drawn hollow in each session.';

  @override
  String get statsRawVsAdjusted => 'Raw vs adjusted per session';

  @override
  String get statsNeedTwoSessions => 'At least two sessions are needed.';

  @override
  String get statsSeriesRaw => 'Raw';

  @override
  String get statsSeriesAdjusted => 'Adjusted';

  @override
  String statsAvgPerArrow(String value) {
    return 'Average per arrow: $value';
  }

  @override
  String statsAvgPerEnd(String value) {
    return 'Average per end: $value';
  }

  @override
  String statsBestTotal(int best, String average, int complete) {
    String _temp0 = intl.Intl.pluralLogic(
      complete,
      locale: localeName,
      other: '$complete complete',
      one: '1 complete',
    );
    return 'Best total: $best · average total: $average ($_temp0)';
  }

  @override
  String get statsCompHelp =>
      'Competition sessions only. Totals compare finished sessions only; outliers are never excluded here.';

  @override
  String get statsAvgPerArrowTitle => 'Average per arrow';

  @override
  String get statsHistory => 'History';

  @override
  String statsHistoryItem(String arrows, String average) {
    return '$arrows · average $average';
  }

  @override
  String get statsIncomplete => 'incomplete';

  @override
  String get filterTitle => 'Filters';

  @override
  String get filterDates => 'Dates';

  @override
  String get filterFrom => 'From';

  @override
  String get filterTo => 'To';

  @override
  String filterRange(String from, String to) {
    return '$from – $to';
  }

  @override
  String get filterClearDates => 'Clear dates';

  @override
  String get filterMode => 'Mode';

  @override
  String get filterBowType => 'Bow type';

  @override
  String get filterBowProfile => 'Bow profile';

  @override
  String get filterArrowProfile => 'Arrow profile';

  @override
  String get filterNoProfile => 'No profile';

  @override
  String get filterDistance => 'Distance';

  @override
  String get filterFace => 'Target face';

  @override
  String get filterSessions => 'Specific sessions';

  @override
  String filterSessionsCount(int count) {
    return 'Specific sessions ($count)';
  }

  @override
  String get detailTitle => 'Session details';

  @override
  String get detailNotFound => 'Session not found';

  @override
  String get detailResume => 'Resume session';

  @override
  String get detailAverage => 'Average';

  @override
  String get detailMisses => 'Misses';

  @override
  String get detailDistribution => 'Distribution';

  @override
  String detailRoundTitle(int index, String distance, String face) {
    return 'Round $index · $distance · $face';
  }

  @override
  String detailRoundSummary(int total, int max, String average) {
    return '$total/$max · average $average';
  }

  @override
  String detailBestEnd(int value) {
    return 'best end $value';
  }

  @override
  String detailWorstEnd(int value) {
    return 'worst $value';
  }

  @override
  String detailGroupSummary(int count, String spread, String bias) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count arrows',
      one: '1 arrow',
    );
    return 'Grouping ($_temp0 with position): mean spread $spread cm · center $bias cm from the target center.';
  }

  @override
  String get shareMenuTooltip => 'Share or copy';

  @override
  String get shareWhatsapp => 'Share (WhatsApp)';

  @override
  String get shareDiscord => 'Share (Discord)';

  @override
  String get shareCopyWhatsapp => 'Copy for WhatsApp';

  @override
  String get shareCopyDiscord => 'Copy for Discord';

  @override
  String get shareCopiedWhatsapp => 'Copied for WhatsApp';

  @override
  String get shareCopiedDiscord => 'Copied for Discord';

  @override
  String get shareFailed => 'Couldn\'t share. Try again.';

  @override
  String shareTotal(int total, int max) {
    return 'Total: $total/$max';
  }

  @override
  String shareAverage(String average, String arrows) {
    return 'Average per arrow: $average ($arrows)';
  }

  @override
  String shareTensMisses(int tens, int xs, int misses) {
    return '10+X: $tens · X: $xs · Misses: $misses';
  }

  @override
  String get shareByRound => 'By round';

  @override
  String shareRoundLine(
    int index,
    String distance,
    String face,
    int total,
    int max,
    String average,
  ) {
    return '$index. $distance · $face: $total/$max (average $average)';
  }

  @override
  String shareBestWorst(int best, int worst) {
    return '⬆️ Best end: $best · ⬇️ Worst: $worst';
  }

  @override
  String get shareGrouping => 'Grouping';

  @override
  String shareGroupRound(int index) {
    return 'Round $index: ';
  }

  @override
  String shareGroupLine(int count, String spread, String bias) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count arrows',
      one: '1 arrow',
    );
    return '$_temp0 · mean spread $spread cm · center $bias';
  }

  @override
  String get shareCentered => 'centered';

  @override
  String shareOffCenter(String distance, String direction) {
    return '$distance cm towards $direction';
  }

  @override
  String get shareDirUp => 'up';

  @override
  String get shareDirDown => 'down';

  @override
  String get shareDirLeft => 'left';

  @override
  String get shareDirRight => 'right';

  @override
  String unscoredImpactsRecorded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count impacts recorded',
      one: '1 impact recorded',
    );
    return '$_temp0';
  }

  @override
  String get unscoredMarkOutliers => 'Mark outliers';

  @override
  String get unscoredMarkOutliersHint =>
      'Outliers are drawn hollow and don\'t count in the adjusted figures. They are never deleted.';

  @override
  String unscoredSigmaAll(String value) {
    return 'Dispersion σ: $value (all impacts)';
  }

  @override
  String get unscoredSigmaTitle => 'Dispersion σ (1 mrad = 1 cm at 10 m)';

  @override
  String unscoredRaw(String value) {
    return 'Raw (all impacts): $value';
  }

  @override
  String unscoredAdjusted(String value) {
    return 'Adjusted (no outliers): $value';
  }

  @override
  String unscoredExcluded(int excluded, int total, String percent) {
    return 'Excluded: $excluded of $total ($percent)';
  }

  @override
  String unscoredMapStats(String radius, String sigma, String offset) {
    return 'Mean radius $radius cm · σ $sigma cm · center $offset cm from the target';
  }

  @override
  String unscoredTooFew(int min) {
    return 'Fewer than $min impacts: none are excluded.';
  }

  @override
  String unscoredOutliersExcluded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count outliers excluded from the adjusted figures',
      one: '1 outlier excluded from the adjusted figures',
    );
    return '$_temp0';
  }

  @override
  String get unscoredLegendOutlier =>
      'Hollow ring = outlier (excluded from the adjusted figures)';

  @override
  String get setupTitleScored => 'New scored session';

  @override
  String setupTitleMode(String mode) {
    return 'New session: $mode';
  }

  @override
  String get setupTemplateLabel => 'Quick template';

  @override
  String get setupTemplateCustom => 'Custom';

  @override
  String get setupNameLabel => 'Name (optional)';

  @override
  String get setupModeLabel => 'Mode';

  @override
  String get setupModeShortCompetition => 'Competition';

  @override
  String get setupModeShortTraining => 'Training';

  @override
  String get setupModeShortArrowSelection => 'Arrows';

  @override
  String get setupModeHintCompetition => 'Scored. Counts towards your results.';

  @override
  String get setupModeHintTraining =>
      'Only records where each arrow lands; grouping is analyzed without scoring.';

  @override
  String get setupModeHintArrowSelection =>
      'Not scored: records each arrow\'s number and impact so you can pick your best arrows.';

  @override
  String get setupBowProfileOptional => 'Bow profile (optional)';

  @override
  String get setupArrowProfileOptional => 'Arrow profile (optional)';

  @override
  String get setupArrowProfileRequired => 'Arrow profile (required)';

  @override
  String get setupNoProfile => 'No profile';

  @override
  String get setupCreateProfiles => 'Create equipment profiles';

  @override
  String get setupBowTypeLabel => 'Bow type';

  @override
  String get setupIndoorTitle => 'Indoor';

  @override
  String get setupIndoorHintCompound =>
      'Compound indoors: only the inner 10 (X) scores 10';

  @override
  String get setupIndoorHintDefault =>
      'Shooting in a covered venue (18 / 25 m)';

  @override
  String setupRoundsSummary(int rounds, String arrows) {
    return 'Rounds ($rounds) · $arrows';
  }

  @override
  String get setupAddRound => 'Add round';

  @override
  String get setupRemoveRound => 'Remove round';

  @override
  String setupRoundTitle(int n) {
    return 'Round $n';
  }

  @override
  String get setupFaceLabel => 'Target face';

  @override
  String get setupDistanceLabel => 'Distance';

  @override
  String setupDistanceOfficial(String distance) {
    return '$distance  (official)';
  }

  @override
  String get setupEndsLabel => 'Ends';

  @override
  String get setupArrowsPerEndLabel => 'Arrows/end';

  @override
  String get setupDecrease => 'Decrease';

  @override
  String get setupIncrease => 'Increase';

  @override
  String get setupStart => 'Start';

  @override
  String get setupErrIndoorTooFar =>
      'Indoor is only valid for distances of 25 m or less.';

  @override
  String get setupErrCompoundTriple =>
      'With a triple face on compound, turn on \"Indoor\" (inner 10).';

  @override
  String get setupErrPickArrows => 'Choose the arrow profile you will number.';

  @override
  String get setupErrCreateFailed => 'Couldn\'t create the session.';

  @override
  String get scoringLoadFailed => 'Couldn\'t load the session';

  @override
  String get scoringNotFound => 'Session not found';

  @override
  String get scoringUndoTooltip => 'Undo last arrow';

  @override
  String get scoringEntryKeypad => 'Keypad';

  @override
  String get scoringEntryPosition => 'Position';

  @override
  String scoringRoundHeader(int n, String distance, String face) {
    return 'Round $n · $distance · $face';
  }

  @override
  String get scoringAverage => 'average';

  @override
  String scoringTotalsSub(int max, int done, int planned) {
    return 'of $max · $done/$planned arrows';
  }

  @override
  String get scoringCompoundIndoorNote =>
      'Compound indoors: only the inner 10 scores 10';

  @override
  String scoringImpactsProgress(int done, int planned) {
    return '$done/$planned impacts';
  }

  @override
  String scoringModeUnscored(String mode) {
    return '$mode · not scored';
  }

  @override
  String scoringModeWithProfile(String mode, String profile) {
    return '$mode · $profile';
  }

  @override
  String get scoringMeanRadius => 'mean radius';

  @override
  String scoringMeanRadiusOutliers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count outliers',
      one: '1 outlier',
    );
    return 'mean radius · $_temp0';
  }

  @override
  String scoringCompletedScored(int total, int max) {
    return 'Session complete: $total/$max';
  }

  @override
  String scoringCompletedUnscored(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count impacts',
      one: '1 impact',
    );
    return 'Session complete: $_temp0';
  }

  @override
  String get scoringViewRanking => 'View arrow ranking';

  @override
  String get scoringViewSummary => 'View summary and share';

  @override
  String get entryTapPrompt => 'Tap the target where the arrow landed';

  @override
  String get entryComputed => 'Calculated';

  @override
  String entryCorrected(String value) {
    return 'Corrected (was $value)';
  }

  @override
  String get entryConfirm => 'Confirm';

  @override
  String get entryConfirmImpact => 'Confirm impact';

  @override
  String entryConfirmArrow(int n) {
    return 'Confirm arrow $n';
  }

  @override
  String get entryPickArrowNumber => 'Choose the arrow number';

  @override
  String targetSpot(int n) {
    return 'Spot $n';
  }

  @override
  String targetSemantics(String face) {
    return '$face target. Tap where the arrow landed.';
  }

  @override
  String get targetImpactMapEmpty => 'Impact map with no positioned arrows';

  @override
  String targetImpactMapSummary(String arrows, String radius) {
    return 'Impact map: $arrows, mean dispersion $radius centimeters';
  }

  @override
  String get keypadMiss => 'Miss';

  @override
  String get keypadInnerTen => 'Inner 10';
}
