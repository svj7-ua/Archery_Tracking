import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Archery Tracker'**
  String get appName;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navStats.
  ///
  /// In en, this message translates to:
  /// **'Statistics'**
  String get navStats;

  /// No description provided for @navEquipment.
  ///
  /// In en, this message translates to:
  /// **'Equipment'**
  String get navEquipment;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @commonDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get commonDelete;

  /// No description provided for @commonSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commonSave;

  /// No description provided for @commonEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get commonEdit;

  /// No description provided for @commonDuplicate.
  ///
  /// In en, this message translates to:
  /// **'Duplicate'**
  String get commonDuplicate;

  /// No description provided for @commonRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get commonRetry;

  /// No description provided for @commonApply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get commonApply;

  /// No description provided for @commonReset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get commonReset;

  /// No description provided for @commonImport.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get commonImport;

  /// No description provided for @commonUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get commonUndo;

  /// No description provided for @commonStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get commonStart;

  /// No description provided for @commonDash.
  ///
  /// In en, this message translates to:
  /// **'—'**
  String get commonDash;

  /// No description provided for @commonGoHome.
  ///
  /// In en, this message translates to:
  /// **'Go to home'**
  String get commonGoHome;

  /// No description provided for @commonNotFound.
  ///
  /// In en, this message translates to:
  /// **'Page not found'**
  String get commonNotFound;

  /// No description provided for @commonLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the data.'**
  String get commonLoadError;

  /// No description provided for @commonDeleteIrreversible.
  ///
  /// In en, this message translates to:
  /// **'This action can\'t be undone.'**
  String get commonDeleteIrreversible;

  /// No description provided for @commonMeters.
  ///
  /// In en, this message translates to:
  /// **'{value} m'**
  String commonMeters(String value);

  /// No description provided for @commonCentimeters.
  ///
  /// In en, this message translates to:
  /// **'{value} cm'**
  String commonCentimeters(String value);

  /// No description provided for @commonArrows.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 arrow} other{{count} arrows}}'**
  String commonArrows(int count);

  /// No description provided for @commonSessions.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 session} other{{count} sessions}}'**
  String commonSessions(int count);

  /// No description provided for @commonImpacts.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 impact} other{{count} impacts}}'**
  String commonImpacts(int count);

  /// No description provided for @commonIndoor.
  ///
  /// In en, this message translates to:
  /// **'Indoor'**
  String get commonIndoor;

  /// No description provided for @modeCompetition.
  ///
  /// In en, this message translates to:
  /// **'Competition'**
  String get modeCompetition;

  /// No description provided for @modeTraining.
  ///
  /// In en, this message translates to:
  /// **'Training'**
  String get modeTraining;

  /// No description provided for @modeArrowSelection.
  ///
  /// In en, this message translates to:
  /// **'Best arrow selection'**
  String get modeArrowSelection;

  /// No description provided for @bowRecurve.
  ///
  /// In en, this message translates to:
  /// **'Recurve'**
  String get bowRecurve;

  /// No description provided for @bowCompound.
  ///
  /// In en, this message translates to:
  /// **'Compound'**
  String get bowCompound;

  /// No description provided for @bowBarebow.
  ///
  /// In en, this message translates to:
  /// **'Barebow'**
  String get bowBarebow;

  /// No description provided for @faceWa122.
  ///
  /// In en, this message translates to:
  /// **'122 cm'**
  String get faceWa122;

  /// No description provided for @faceWa80.
  ///
  /// In en, this message translates to:
  /// **'80 cm'**
  String get faceWa80;

  /// No description provided for @faceWa80r.
  ///
  /// In en, this message translates to:
  /// **'80 cm reduced (5–10)'**
  String get faceWa80r;

  /// No description provided for @faceWa60.
  ///
  /// In en, this message translates to:
  /// **'60 cm'**
  String get faceWa60;

  /// No description provided for @faceWa40.
  ///
  /// In en, this message translates to:
  /// **'40 cm'**
  String get faceWa40;

  /// No description provided for @faceWa40t.
  ///
  /// In en, this message translates to:
  /// **'40 cm vertical triple (6–10)'**
  String get faceWa40t;

  /// No description provided for @tplR70.
  ///
  /// In en, this message translates to:
  /// **'70 m round (72 arrows)'**
  String get tplR70;

  /// No description provided for @tplC50.
  ///
  /// In en, this message translates to:
  /// **'50 m compound round (72 arrows)'**
  String get tplC50;

  /// No description provided for @tplB50.
  ///
  /// In en, this message translates to:
  /// **'50 m barebow round (72 arrows)'**
  String get tplB50;

  /// No description provided for @tplI18t.
  ///
  /// In en, this message translates to:
  /// **'Indoor 18 m triple (60 arrows)'**
  String get tplI18t;

  /// No description provided for @tplI18.
  ///
  /// In en, this message translates to:
  /// **'Indoor 18 m single face (60 arrows)'**
  String get tplI18;

  /// No description provided for @tplI25.
  ///
  /// In en, this message translates to:
  /// **'Indoor 25 m (60 arrows)'**
  String get tplI25;

  /// No description provided for @tplR1440.
  ///
  /// In en, this message translates to:
  /// **'1440 round (144 arrows)'**
  String get tplR1440;

  /// No description provided for @oppBeginner.
  ///
  /// In en, this message translates to:
  /// **'Beginner'**
  String get oppBeginner;

  /// No description provided for @oppIntermediate.
  ///
  /// In en, this message translates to:
  /// **'Intermediate'**
  String get oppIntermediate;

  /// No description provided for @oppAdvanced.
  ///
  /// In en, this message translates to:
  /// **'Advanced'**
  String get oppAdvanced;

  /// No description provided for @oppElite.
  ///
  /// In en, this message translates to:
  /// **'Elite'**
  String get oppElite;

  /// No description provided for @oppOlympic.
  ///
  /// In en, this message translates to:
  /// **'Olympic'**
  String get oppOlympic;

  /// No description provided for @matchSets.
  ///
  /// In en, this message translates to:
  /// **'Sets'**
  String get matchSets;

  /// No description provided for @matchCumulative.
  ///
  /// In en, this message translates to:
  /// **'Cumulative'**
  String get matchCumulative;

  /// No description provided for @homeNewSession.
  ///
  /// In en, this message translates to:
  /// **'New session'**
  String get homeNewSession;

  /// No description provided for @homeInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get homeInProgress;

  /// No description provided for @homeRecent.
  ///
  /// In en, this message translates to:
  /// **'Sessions'**
  String get homeRecent;

  /// No description provided for @homeEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No sessions yet'**
  String get homeEmptyTitle;

  /// No description provided for @homeEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Record your first session to start tracking your scores and groups.'**
  String get homeEmptyBody;

  /// No description provided for @homeStatSessions.
  ///
  /// In en, this message translates to:
  /// **'Sessions'**
  String get homeStatSessions;

  /// No description provided for @homeStatArrows30.
  ///
  /// In en, this message translates to:
  /// **'Arrows'**
  String get homeStatArrows30;

  /// No description provided for @homeStatLast30.
  ///
  /// In en, this message translates to:
  /// **'Last 30 days'**
  String get homeStatLast30;

  /// No description provided for @homeStatAvg30.
  ///
  /// In en, this message translates to:
  /// **'Avg/arrow'**
  String get homeStatAvg30;

  /// No description provided for @homeQuickElimination.
  ///
  /// In en, this message translates to:
  /// **'Elimination match'**
  String get homeQuickElimination;

  /// No description provided for @homeQuickEliminationHint.
  ///
  /// In en, this message translates to:
  /// **'Practice a head-to-head match against a simulated opponent'**
  String get homeQuickEliminationHint;

  /// No description provided for @homeSessionProgress.
  ///
  /// In en, this message translates to:
  /// **'{done}/{planned} arrows'**
  String homeSessionProgress(int done, int planned);

  /// No description provided for @homeDeleteSessionTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete session?'**
  String get homeDeleteSessionTitle;

  /// No description provided for @homeDeleteSessionTooltip.
  ///
  /// In en, this message translates to:
  /// **'Delete session'**
  String get homeDeleteSessionTooltip;

  /// No description provided for @homeUntitledScored.
  ///
  /// In en, this message translates to:
  /// **'Scored session'**
  String get homeUntitledScored;

  /// No description provided for @settingsAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearance;

  /// No description provided for @settingsTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsTheme;

  /// No description provided for @settingsThemeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get settingsThemeSystem;

  /// No description provided for @settingsThemeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get settingsThemeLight;

  /// No description provided for @settingsThemeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get settingsThemeDark;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @settingsLanguageSystem.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get settingsLanguageSystem;

  /// No description provided for @settingsLanguageSystemHint.
  ///
  /// In en, this message translates to:
  /// **'Uses your device language (English if not supported)'**
  String get settingsLanguageSystemHint;

  /// No description provided for @settingsData.
  ///
  /// In en, this message translates to:
  /// **'Data'**
  String get settingsData;

  /// No description provided for @settingsExport.
  ///
  /// In en, this message translates to:
  /// **'Export backup'**
  String get settingsExport;

  /// No description provided for @settingsExportHint.
  ///
  /// In en, this message translates to:
  /// **'Share a JSON file with all sessions and profiles'**
  String get settingsExportHint;

  /// No description provided for @settingsImport.
  ///
  /// In en, this message translates to:
  /// **'Import backup'**
  String get settingsImport;

  /// No description provided for @settingsImportHint.
  ///
  /// In en, this message translates to:
  /// **'Paste a previously exported JSON backup'**
  String get settingsImportHint;

  /// No description provided for @settingsImportPaste.
  ///
  /// In en, this message translates to:
  /// **'Paste the exported JSON here'**
  String get settingsImportPaste;

  /// No description provided for @settingsBackupSubject.
  ///
  /// In en, this message translates to:
  /// **'Archery Tracker backup'**
  String get settingsBackupSubject;

  /// No description provided for @settingsExportDone.
  ///
  /// In en, this message translates to:
  /// **'Backup shared and copied to the clipboard'**
  String get settingsExportDone;

  /// No description provided for @settingsExportFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t export the backup.'**
  String get settingsExportFailed;

  /// No description provided for @settingsImportFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t import the backup.'**
  String get settingsImportFailed;

  /// No description provided for @settingsImportNothing.
  ///
  /// In en, this message translates to:
  /// **'The backup had no sessions'**
  String get settingsImportNothing;

  /// No description provided for @settingsImportNew.
  ///
  /// In en, this message translates to:
  /// **'{count} new'**
  String settingsImportNew(int count);

  /// No description provided for @settingsImportUpdated.
  ///
  /// In en, this message translates to:
  /// **'{count} updated'**
  String settingsImportUpdated(int count);

  /// No description provided for @settingsImportKept.
  ///
  /// In en, this message translates to:
  /// **'{count} already existed (local copies kept)'**
  String settingsImportKept(int count);

  /// No description provided for @settingsImportSkipped.
  ///
  /// In en, this message translates to:
  /// **'{count} invalid sessions skipped'**
  String settingsImportSkipped(int count);

  /// No description provided for @settingsAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsAbout;

  /// No description provided for @settingsVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String settingsVersion(String version);

  /// No description provided for @settingsLicense.
  ///
  /// In en, this message translates to:
  /// **'Licensed under PolyForm Strict 1.0.0'**
  String get settingsLicense;

  /// No description provided for @backupErrTooLarge.
  ///
  /// In en, this message translates to:
  /// **'The backup is too large.'**
  String get backupErrTooLarge;

  /// No description provided for @backupErrInvalidJson.
  ///
  /// In en, this message translates to:
  /// **'The text is not valid JSON.'**
  String get backupErrInvalidJson;

  /// No description provided for @backupErrNotABackup.
  ///
  /// In en, this message translates to:
  /// **'This is not an Archery Tracker backup.'**
  String get backupErrNotABackup;

  /// No description provided for @backupErrNewerVersion.
  ///
  /// In en, this message translates to:
  /// **'The backup was made with a newer version of the app.'**
  String get backupErrNewerVersion;

  /// No description provided for @backupErrTooManySessions.
  ///
  /// In en, this message translates to:
  /// **'The backup has too many sessions.'**
  String get backupErrTooManySessions;

  /// No description provided for @saveArrowFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save the last arrow. Try again.'**
  String get saveArrowFailed;

  /// No description provided for @equipSpine.
  ///
  /// In en, this message translates to:
  /// **'spine {value}'**
  String equipSpine(String value);

  /// No description provided for @equipPointWeight.
  ///
  /// In en, this message translates to:
  /// **'point {value} gr'**
  String equipPointWeight(String value);

  /// No description provided for @equipTabBows.
  ///
  /// In en, this message translates to:
  /// **'Bows'**
  String get equipTabBows;

  /// No description provided for @equipTabArrows.
  ///
  /// In en, this message translates to:
  /// **'Arrows'**
  String get equipTabArrows;

  /// No description provided for @equipNewBow.
  ///
  /// In en, this message translates to:
  /// **'New bow'**
  String get equipNewBow;

  /// No description provided for @equipNewArrows.
  ///
  /// In en, this message translates to:
  /// **'New arrows'**
  String get equipNewArrows;

  /// No description provided for @equipEditBow.
  ///
  /// In en, this message translates to:
  /// **'Edit bow'**
  String get equipEditBow;

  /// No description provided for @equipEditArrows.
  ///
  /// In en, this message translates to:
  /// **'Edit arrows'**
  String get equipEditArrows;

  /// No description provided for @equipMoreActions.
  ///
  /// In en, this message translates to:
  /// **'More actions'**
  String get equipMoreActions;

  /// No description provided for @equipRevision.
  ///
  /// In en, this message translates to:
  /// **'revision {n}'**
  String equipRevision(int n);

  /// No description provided for @equipCopyName.
  ///
  /// In en, this message translates to:
  /// **'{name} (copy)'**
  String equipCopyName(String name);

  /// No description provided for @equipDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete “{name}”?'**
  String equipDeleteTitle(String name);

  /// No description provided for @equipDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'Saved sessions keep the setup they used.'**
  String get equipDeleteBody;

  /// No description provided for @equipEmptyBowsTitle.
  ///
  /// In en, this message translates to:
  /// **'No bow profiles yet'**
  String get equipEmptyBowsTitle;

  /// No description provided for @equipEmptyBowsBody.
  ///
  /// In en, this message translates to:
  /// **'Create bow profiles (draw weight, brace height…) to compare which setup groups best.'**
  String get equipEmptyBowsBody;

  /// No description provided for @equipEmptyArrowsTitle.
  ///
  /// In en, this message translates to:
  /// **'No arrow profiles yet'**
  String get equipEmptyArrowsTitle;

  /// No description provided for @equipEmptyArrowsBody.
  ///
  /// In en, this message translates to:
  /// **'Create arrow profiles (spine, point weight…) to compare them and pick your best arrows.'**
  String get equipEmptyArrowsBody;

  /// No description provided for @equipBowRevisionNote.
  ///
  /// In en, this message translates to:
  /// **'Changing the draw weight or brace height creates a new revision; earlier sessions keep the old values.'**
  String get equipBowRevisionNote;

  /// No description provided for @equipArrowRevisionNote.
  ///
  /// In en, this message translates to:
  /// **'Changing the specifications creates a new revision; earlier sessions keep the old ones.'**
  String get equipArrowRevisionNote;

  /// No description provided for @equipFieldName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get equipFieldName;

  /// No description provided for @equipFieldDrawWeight.
  ///
  /// In en, this message translates to:
  /// **'Limb draw weight (lb)'**
  String get equipFieldDrawWeight;

  /// No description provided for @equipFieldBrace.
  ///
  /// In en, this message translates to:
  /// **'Brace height (cm)'**
  String get equipFieldBrace;

  /// No description provided for @equipFieldArrowCount.
  ///
  /// In en, this message translates to:
  /// **'Number of arrows (numbered 1…N)'**
  String get equipFieldArrowCount;

  /// No description provided for @equipFieldMaker.
  ///
  /// In en, this message translates to:
  /// **'Maker (optional)'**
  String get equipFieldMaker;

  /// No description provided for @equipFieldModel.
  ///
  /// In en, this message translates to:
  /// **'Model (optional)'**
  String get equipFieldModel;

  /// No description provided for @equipFieldSpine.
  ///
  /// In en, this message translates to:
  /// **'Spine'**
  String get equipFieldSpine;

  /// No description provided for @equipFieldDiameter.
  ///
  /// In en, this message translates to:
  /// **'Diameter (mm)'**
  String get equipFieldDiameter;

  /// No description provided for @equipFieldShaftWeight.
  ///
  /// In en, this message translates to:
  /// **'Shaft weight (gr)'**
  String get equipFieldShaftWeight;

  /// No description provided for @equipFieldPointWeight.
  ///
  /// In en, this message translates to:
  /// **'Point weight (gr)'**
  String get equipFieldPointWeight;

  /// No description provided for @equipLabelDrawWeight.
  ///
  /// In en, this message translates to:
  /// **'Draw weight (lb)'**
  String get equipLabelDrawWeight;

  /// No description provided for @equipLabelBrace.
  ///
  /// In en, this message translates to:
  /// **'Brace height (cm)'**
  String get equipLabelBrace;

  /// No description provided for @equipLabelDiameter.
  ///
  /// In en, this message translates to:
  /// **'Diameter (mm)'**
  String get equipLabelDiameter;

  /// No description provided for @equipLabelShaftWeight.
  ///
  /// In en, this message translates to:
  /// **'Shaft weight (gr)'**
  String get equipLabelShaftWeight;

  /// No description provided for @equipLabelPointWeight.
  ///
  /// In en, this message translates to:
  /// **'Point (gr)'**
  String get equipLabelPointWeight;

  /// No description provided for @equipErrNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a name'**
  String get equipErrNameRequired;

  /// No description provided for @equipErrNameTooLong.
  ///
  /// In en, this message translates to:
  /// **'Name is too long'**
  String get equipErrNameTooLong;

  /// No description provided for @equipErrArrowCount.
  ///
  /// In en, this message translates to:
  /// **'Number of arrows: between 1 and 99'**
  String get equipErrArrowCount;

  /// No description provided for @equipErrRange.
  ///
  /// In en, this message translates to:
  /// **'{label}: value between {min} and {max}'**
  String equipErrRange(String label, String min, String max);

  /// No description provided for @rankingTitle.
  ///
  /// In en, this message translates to:
  /// **'Arrow ranking'**
  String get rankingTitle;

  /// No description provided for @rankingHowTooltip.
  ///
  /// In en, this message translates to:
  /// **'How it\'s calculated'**
  String get rankingHowTooltip;

  /// No description provided for @rankingTop6.
  ///
  /// In en, this message translates to:
  /// **'Top 6 · qualification'**
  String get rankingTop6;

  /// No description provided for @rankingTop3.
  ///
  /// In en, this message translates to:
  /// **'Top 3 · eliminations'**
  String get rankingTop3;

  /// No description provided for @rankingGroupHint.
  ///
  /// In en, this message translates to:
  /// **'Grouping at {distance}, without each round\'s aim offset. Tick the arrows you want to see.'**
  String rankingGroupHint(String distance);

  /// No description provided for @rankingGroupMapSemantics.
  ///
  /// In en, this message translates to:
  /// **'Grouping of the selected arrows on the target'**
  String get rankingGroupMapSemantics;

  /// No description provided for @rankingArrowName.
  ///
  /// In en, this message translates to:
  /// **'Arrow {n}'**
  String rankingArrowName(int n);

  /// No description provided for @rankingArrowRanked.
  ///
  /// In en, this message translates to:
  /// **'#{rank} · Arrow {n}'**
  String rankingArrowRanked(int rank, int n);

  /// No description provided for @rankingInsufficient.
  ///
  /// In en, this message translates to:
  /// **'Insufficient data ({shots}/{min} impacts)'**
  String rankingInsufficient(int shots, int min);

  /// No description provided for @rankingSigmaRadius.
  ///
  /// In en, this message translates to:
  /// **'σ {sigma} · mean radius {radius}'**
  String rankingSigmaRadius(String sigma, String radius);

  /// No description provided for @rankingProvisional.
  ///
  /// In en, this message translates to:
  /// **'Provisional (1 session) · σ {sigma}'**
  String rankingProvisional(String sigma);

  /// No description provided for @rankingOffset.
  ///
  /// In en, this message translates to:
  /// **'group offset {value}'**
  String rankingOffset(String value);

  /// No description provided for @rankingWarnNoImpacts.
  ///
  /// In en, this message translates to:
  /// **'No impacts recorded yet.'**
  String get rankingWarnNoImpacts;

  /// No description provided for @rankingWarnInsufficient.
  ///
  /// In en, this message translates to:
  /// **'Insufficient data: at least 3 arrows with {min} or more impacts are needed (there are {count}).'**
  String rankingWarnInsufficient(int min, int count);

  /// No description provided for @rankingWarnTop6.
  ///
  /// In en, this message translates to:
  /// **'Insufficient data for the Top 6: only {count} arrows have {min} or more impacts.'**
  String rankingWarnTop6(int min, int count);

  /// No description provided for @rankingWarnProvisional.
  ///
  /// In en, this message translates to:
  /// **'Some Top 6 arrows only have data from one session (provisional). Repeat the selection on another day to confirm.'**
  String get rankingWarnProvisional;

  /// No description provided for @rankingMethodTitle.
  ///
  /// In en, this message translates to:
  /// **'How arrows are chosen'**
  String get rankingMethodTitle;

  /// No description provided for @rankingMethodBody.
  ///
  /// In en, this message translates to:
  /// **'• Only the best-arrow-selection sessions of this profile (same revision) are used.\n• Each impact is converted to mrad so different distances can be combined, and each round\'s aim offset is subtracted: the arrow is compared, not the day.\n• For each arrow, its dispersion σ around its own center is measured: σ = √(Σd² / (2(n−1))). How far it lands from the target center does not matter.\n• With few impacts a small σ can be luck, so it is pulled toward the profile\'s mean σ (more the fewer impacts there are): an arrow with 2 impacts does not beat one with 10.\n• Only arrows with {min} or more impacts enter the ranking. If the data comes from a single session, the result is provisional.\n• “Group offset” shows whether an arrow, even if tightly grouped, lands in a different place than the rest.'**
  String rankingMethodBody(int min);

  /// No description provided for @rankingMethodOk.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get rankingMethodOk;

  /// No description provided for @elimTitle.
  ///
  /// In en, this message translates to:
  /// **'Elimination match'**
  String get elimTitle;

  /// No description provided for @elimRestartTooltip.
  ///
  /// In en, this message translates to:
  /// **'Restart'**
  String get elimRestartTooltip;

  /// No description provided for @elimSetupIntro.
  ///
  /// In en, this message translates to:
  /// **'Practice elimination matches against a simulated opponent. Nothing is saved.'**
  String get elimSetupIntro;

  /// No description provided for @elimFormat.
  ///
  /// In en, this message translates to:
  /// **'Format'**
  String get elimFormat;

  /// No description provided for @elimRulesSets.
  ///
  /// In en, this message translates to:
  /// **'Recurve / barebow: sets of 3 arrows. Set won = 2 points, tie = 1. First to 6 wins. At 5-5: shoot-off arrow.'**
  String get elimRulesSets;

  /// No description provided for @elimRulesCumulative.
  ///
  /// In en, this message translates to:
  /// **'Compound: 5 ends of 3 arrows (max. 150). Highest total wins. Tie: shoot-off arrow.'**
  String get elimRulesCumulative;

  /// No description provided for @elimOpponentLevel.
  ///
  /// In en, this message translates to:
  /// **'Opponent level'**
  String get elimOpponentLevel;

  /// No description provided for @elimOpponentRange.
  ///
  /// In en, this message translates to:
  /// **'Opponent\'s score per 3-arrow end: {lo} – {hi}'**
  String elimOpponentRange(String lo, String hi);

  /// No description provided for @elimYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get elimYou;

  /// No description provided for @elimOpponent.
  ///
  /// In en, this message translates to:
  /// **'Opponent'**
  String get elimOpponent;

  /// No description provided for @elimOpponentWithLevel.
  ///
  /// In en, this message translates to:
  /// **'Opponent · {level}'**
  String elimOpponentWithLevel(String level);

  /// No description provided for @elimScoreUnitSets.
  ///
  /// In en, this message translates to:
  /// **'points (to 6)'**
  String get elimScoreUnitSets;

  /// No description provided for @elimScoreUnitCumulative.
  ///
  /// In en, this message translates to:
  /// **'total'**
  String get elimScoreUnitCumulative;

  /// No description provided for @elimSetN.
  ///
  /// In en, this message translates to:
  /// **'Set {n}'**
  String elimSetN(int n);

  /// No description provided for @elimEndN.
  ///
  /// In en, this message translates to:
  /// **'End {n}'**
  String elimEndN(int n);

  /// No description provided for @elimSetUser.
  ///
  /// In en, this message translates to:
  /// **'+2 for you'**
  String get elimSetUser;

  /// No description provided for @elimSetOpponent.
  ///
  /// In en, this message translates to:
  /// **'+2 to opponent'**
  String get elimSetOpponent;

  /// No description provided for @elimSetDraw.
  ///
  /// In en, this message translates to:
  /// **'1 - 1'**
  String get elimSetDraw;

  /// No description provided for @elimWon.
  ///
  /// In en, this message translates to:
  /// **'You won!'**
  String get elimWon;

  /// No description provided for @elimLost.
  ///
  /// In en, this message translates to:
  /// **'The opponent won'**
  String get elimLost;

  /// No description provided for @elimRematch.
  ///
  /// In en, this message translates to:
  /// **'Rematch'**
  String get elimRematch;

  /// No description provided for @elimShootOffPrompt.
  ///
  /// In en, this message translates to:
  /// **'Shoot-off: score your arrow'**
  String get elimShootOffPrompt;

  /// No description provided for @elimShootOffTitle.
  ///
  /// In en, this message translates to:
  /// **'Shoot-off arrow'**
  String get elimShootOffTitle;

  /// No description provided for @elimShootOffRule.
  ///
  /// In en, this message translates to:
  /// **'The higher-value arrow wins; if tied, the one closer to the center.'**
  String get elimShootOffRule;

  /// No description provided for @elimTied.
  ///
  /// In en, this message translates to:
  /// **'Tied on value. The opponent\'s arrow is {distance} from the center.'**
  String elimTied(String distance);

  /// No description provided for @elimYourDistance.
  ///
  /// In en, this message translates to:
  /// **'Yours is at (cm)'**
  String get elimYourDistance;

  /// No description provided for @elimCompare.
  ///
  /// In en, this message translates to:
  /// **'Compare'**
  String get elimCompare;

  /// No description provided for @elimOrPickCloser.
  ///
  /// In en, this message translates to:
  /// **'or tell which one is closer:'**
  String get elimOrPickCloser;

  /// No description provided for @elimMine.
  ///
  /// In en, this message translates to:
  /// **'Mine'**
  String get elimMine;

  /// No description provided for @elimOpponents.
  ///
  /// In en, this message translates to:
  /// **'The opponent\'s'**
  String get elimOpponents;

  /// No description provided for @elimAbandonTitle.
  ///
  /// In en, this message translates to:
  /// **'Abandon the match?'**
  String get elimAbandonTitle;

  /// No description provided for @elimAbandonBody.
  ///
  /// In en, this message translates to:
  /// **'The current score will be lost.'**
  String get elimAbandonBody;

  /// No description provided for @elimKeepPlaying.
  ///
  /// In en, this message translates to:
  /// **'Keep playing'**
  String get elimKeepPlaying;

  /// No description provided for @elimAbandon.
  ///
  /// In en, this message translates to:
  /// **'Abandon'**
  String get elimAbandon;

  /// No description provided for @statsTitle.
  ///
  /// In en, this message translates to:
  /// **'Statistics'**
  String get statsTitle;

  /// No description provided for @statsFilters.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get statsFilters;

  /// No description provided for @statsTabGeneral.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get statsTabGeneral;

  /// No description provided for @statsTabEquipment.
  ///
  /// In en, this message translates to:
  /// **'Equipment'**
  String get statsTabEquipment;

  /// No description provided for @statsTabTraining.
  ///
  /// In en, this message translates to:
  /// **'Training'**
  String get statsTabTraining;

  /// No description provided for @statsTabCompetition.
  ///
  /// In en, this message translates to:
  /// **'Competition'**
  String get statsTabCompetition;

  /// No description provided for @statsNoFilters.
  ///
  /// In en, this message translates to:
  /// **'No filters · {sessions}'**
  String statsNoFilters(String sessions);

  /// No description provided for @statsFilteredSummary.
  ///
  /// In en, this message translates to:
  /// **'{shown} of {total, plural, =1{1 session} other{{total} sessions}} · {filters}'**
  String statsFilteredSummary(int shown, int total, String filters);

  /// No description provided for @statsFilterBow.
  ///
  /// In en, this message translates to:
  /// **'Bow: {name}'**
  String statsFilterBow(String name);

  /// No description provided for @statsFilterArrows.
  ///
  /// In en, this message translates to:
  /// **'Arrows: {name}'**
  String statsFilterArrows(String name);

  /// No description provided for @statsFilterNoProfile.
  ///
  /// In en, this message translates to:
  /// **'no profile'**
  String get statsFilterNoProfile;

  /// No description provided for @statsFilterFaces.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 target face} other{{count} target faces}}'**
  String statsFilterFaces(int count);

  /// No description provided for @statsEmptyFiltered.
  ///
  /// In en, this message translates to:
  /// **'No sessions match these filters.'**
  String get statsEmptyFiltered;

  /// No description provided for @statsEmptyTraining.
  ///
  /// In en, this message translates to:
  /// **'No training sessions match these filters.'**
  String get statsEmptyTraining;

  /// No description provided for @statsEmptyCompetition.
  ///
  /// In en, this message translates to:
  /// **'No competition sessions match these filters.'**
  String get statsEmptyCompetition;

  /// No description provided for @statsGeneralHeadline.
  ///
  /// In en, this message translates to:
  /// **'{sessions} · {impacts} with position'**
  String statsGeneralHeadline(String sessions, String impacts);

  /// No description provided for @statsAvgNone.
  ///
  /// In en, this message translates to:
  /// **'Average score: no competition sessions.'**
  String get statsAvgNone;

  /// No description provided for @statsAvgCompetition.
  ///
  /// In en, this message translates to:
  /// **'Average score (competition only): {value} per arrow'**
  String statsAvgCompetition(String value);

  /// No description provided for @statsSigma.
  ///
  /// In en, this message translates to:
  /// **'Dispersion σ: {value}'**
  String statsSigma(String value);

  /// No description provided for @statsApproxCm.
  ///
  /// In en, this message translates to:
  /// **'≈ {cm} cm at {distance}'**
  String statsApproxCm(String cm, String distance);

  /// No description provided for @statsAdjustedSigma.
  ///
  /// In en, this message translates to:
  /// **'Adjusted (training without outliers): {value}'**
  String statsAdjustedSigma(String value);

  /// No description provided for @statsConsistency.
  ///
  /// In en, this message translates to:
  /// **'Consistency between sessions: ±{value} mrad'**
  String statsConsistency(String value);

  /// No description provided for @statsSigmaHelp.
  ///
  /// In en, this message translates to:
  /// **'σ = radial dispersion of the impacts around the center of each group; lower is better. 1 mrad = 1 cm at 10 m.'**
  String get statsSigmaHelp;

  /// No description provided for @statsDispersionTrend.
  ///
  /// In en, this message translates to:
  /// **'Dispersion over time'**
  String get statsDispersionTrend;

  /// No description provided for @statsNeedTwoSessionsImpacts.
  ///
  /// In en, this message translates to:
  /// **'At least two sessions with impacts are needed.'**
  String get statsNeedTwoSessionsImpacts;

  /// No description provided for @statsEquipHelp.
  ///
  /// In en, this message translates to:
  /// **'Grouping is compared (σ in mrad, lower = better), not score. Each bar shows its 80 % interval; with fewer than {minShots} impacts or {minSessions} sessions there isn\'t enough data to draw conclusions.'**
  String statsEquipHelp(int minShots, int minSessions);

  /// No description provided for @statsBowProfiles.
  ///
  /// In en, this message translates to:
  /// **'Bow profiles'**
  String get statsBowProfiles;

  /// No description provided for @statsArrowProfiles.
  ///
  /// In en, this message translates to:
  /// **'Arrow profiles'**
  String get statsArrowProfiles;

  /// No description provided for @statsNoBowSessions.
  ///
  /// In en, this message translates to:
  /// **'No sessions with a bow profile.'**
  String get statsNoBowSessions;

  /// No description provided for @statsNoArrowSessions.
  ///
  /// In en, this message translates to:
  /// **'No sessions with an arrow profile.'**
  String get statsNoArrowSessions;

  /// No description provided for @statsPickArrowsHint.
  ///
  /// In en, this message translates to:
  /// **'To pick your best arrows, create a “Best arrow selection” session.'**
  String get statsPickArrowsHint;

  /// No description provided for @statsArrowsToRank.
  ///
  /// In en, this message translates to:
  /// **'Arrows to rank'**
  String get statsArrowsToRank;

  /// No description provided for @statsTightest.
  ///
  /// In en, this message translates to:
  /// **'Tightest group'**
  String get statsTightest;

  /// No description provided for @statsOutliersExcluded.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 outlier excluded} other{{count} outliers excluded}}'**
  String statsOutliersExcluded(int count);

  /// No description provided for @statsInsufficient.
  ///
  /// In en, this message translates to:
  /// **'Not enough data to compare (minimum {minShots} impacts in {minSessions} sessions).'**
  String statsInsufficient(int minShots, int minSessions);

  /// No description provided for @statsMixedDistances.
  ///
  /// In en, this message translates to:
  /// **'Mixes distances ({distances} m); compared in mrad.'**
  String statsMixedDistances(String distances);

  /// No description provided for @statsClearDifference.
  ///
  /// In en, this message translates to:
  /// **'The difference between “{a}” and “{b}” is clear (the intervals don\'t overlap).'**
  String statsClearDifference(String a, String b);

  /// No description provided for @statsNoClearDifference.
  ///
  /// In en, this message translates to:
  /// **'No clear difference between “{a}” and “{b}”: the intervals overlap.'**
  String statsNoClearDifference(String a, String b);

  /// No description provided for @statsRawGrouping.
  ///
  /// In en, this message translates to:
  /// **'Raw grouping: {value}'**
  String statsRawGrouping(String value);

  /// No description provided for @statsAdjustedGrouping.
  ///
  /// In en, this message translates to:
  /// **'Adjusted grouping: {value}'**
  String statsAdjustedGrouping(String value);

  /// No description provided for @statsOutliersExcludedOf.
  ///
  /// In en, this message translates to:
  /// **'Outliers excluded: {excluded} of {total} ({percent})'**
  String statsOutliersExcludedOf(int excluded, int total, String percent);

  /// No description provided for @statsConsistencyBoth.
  ///
  /// In en, this message translates to:
  /// **'Consistency between sessions: raw ±{raw} · adjusted ±{adjusted} mrad'**
  String statsConsistencyBoth(String raw, String adjusted);

  /// No description provided for @statsOutlierHelp.
  ///
  /// In en, this message translates to:
  /// **'Outliers: impacts unusually far from the center of their own group (MAD, z > 3.5; only with 8 or more impacts). They are never deleted: the original data stays available and outliers are drawn hollow in each session.'**
  String get statsOutlierHelp;

  /// No description provided for @statsRawVsAdjusted.
  ///
  /// In en, this message translates to:
  /// **'Raw vs adjusted per session'**
  String get statsRawVsAdjusted;

  /// No description provided for @statsNeedTwoSessions.
  ///
  /// In en, this message translates to:
  /// **'At least two sessions are needed.'**
  String get statsNeedTwoSessions;

  /// No description provided for @statsSeriesRaw.
  ///
  /// In en, this message translates to:
  /// **'Raw'**
  String get statsSeriesRaw;

  /// No description provided for @statsSeriesAdjusted.
  ///
  /// In en, this message translates to:
  /// **'Adjusted'**
  String get statsSeriesAdjusted;

  /// No description provided for @statsAvgPerArrow.
  ///
  /// In en, this message translates to:
  /// **'Average per arrow: {value}'**
  String statsAvgPerArrow(String value);

  /// No description provided for @statsAvgPerEnd.
  ///
  /// In en, this message translates to:
  /// **'Average per end: {value}'**
  String statsAvgPerEnd(String value);

  /// No description provided for @statsBestTotal.
  ///
  /// In en, this message translates to:
  /// **'Best total: {best} · average total: {average} ({complete, plural, =1{1 complete} other{{complete} complete}})'**
  String statsBestTotal(int best, String average, int complete);

  /// No description provided for @statsCompHelp.
  ///
  /// In en, this message translates to:
  /// **'Competition sessions only. Totals compare finished sessions only; outliers are never excluded here.'**
  String get statsCompHelp;

  /// No description provided for @statsAvgPerArrowTitle.
  ///
  /// In en, this message translates to:
  /// **'Average per arrow'**
  String get statsAvgPerArrowTitle;

  /// No description provided for @statsHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get statsHistory;

  /// No description provided for @statsHistoryItem.
  ///
  /// In en, this message translates to:
  /// **'{arrows} · average {average}'**
  String statsHistoryItem(String arrows, String average);

  /// No description provided for @statsIncomplete.
  ///
  /// In en, this message translates to:
  /// **'incomplete'**
  String get statsIncomplete;

  /// No description provided for @filterTitle.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get filterTitle;

  /// No description provided for @filterDates.
  ///
  /// In en, this message translates to:
  /// **'Dates'**
  String get filterDates;

  /// No description provided for @filterFrom.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get filterFrom;

  /// No description provided for @filterTo.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get filterTo;

  /// No description provided for @filterRange.
  ///
  /// In en, this message translates to:
  /// **'{from} – {to}'**
  String filterRange(String from, String to);

  /// No description provided for @filterClearDates.
  ///
  /// In en, this message translates to:
  /// **'Clear dates'**
  String get filterClearDates;

  /// No description provided for @filterMode.
  ///
  /// In en, this message translates to:
  /// **'Mode'**
  String get filterMode;

  /// No description provided for @filterBowType.
  ///
  /// In en, this message translates to:
  /// **'Bow type'**
  String get filterBowType;

  /// No description provided for @filterBowProfile.
  ///
  /// In en, this message translates to:
  /// **'Bow profile'**
  String get filterBowProfile;

  /// No description provided for @filterArrowProfile.
  ///
  /// In en, this message translates to:
  /// **'Arrow profile'**
  String get filterArrowProfile;

  /// No description provided for @filterNoProfile.
  ///
  /// In en, this message translates to:
  /// **'No profile'**
  String get filterNoProfile;

  /// No description provided for @filterDistance.
  ///
  /// In en, this message translates to:
  /// **'Distance'**
  String get filterDistance;

  /// No description provided for @filterFace.
  ///
  /// In en, this message translates to:
  /// **'Target face'**
  String get filterFace;

  /// No description provided for @filterSessions.
  ///
  /// In en, this message translates to:
  /// **'Specific sessions'**
  String get filterSessions;

  /// No description provided for @filterSessionsCount.
  ///
  /// In en, this message translates to:
  /// **'Specific sessions ({count})'**
  String filterSessionsCount(int count);

  /// No description provided for @detailTitle.
  ///
  /// In en, this message translates to:
  /// **'Session details'**
  String get detailTitle;

  /// No description provided for @detailNotFound.
  ///
  /// In en, this message translates to:
  /// **'Session not found'**
  String get detailNotFound;

  /// No description provided for @detailResume.
  ///
  /// In en, this message translates to:
  /// **'Resume session'**
  String get detailResume;

  /// No description provided for @detailAverage.
  ///
  /// In en, this message translates to:
  /// **'Average'**
  String get detailAverage;

  /// No description provided for @detailMisses.
  ///
  /// In en, this message translates to:
  /// **'Misses'**
  String get detailMisses;

  /// No description provided for @detailDistribution.
  ///
  /// In en, this message translates to:
  /// **'Distribution'**
  String get detailDistribution;

  /// No description provided for @detailRoundTitle.
  ///
  /// In en, this message translates to:
  /// **'Round {index} · {distance} · {face}'**
  String detailRoundTitle(int index, String distance, String face);

  /// No description provided for @detailRoundSummary.
  ///
  /// In en, this message translates to:
  /// **'{total}/{max} · average {average}'**
  String detailRoundSummary(int total, int max, String average);

  /// No description provided for @detailBestEnd.
  ///
  /// In en, this message translates to:
  /// **'best end {value}'**
  String detailBestEnd(int value);

  /// No description provided for @detailWorstEnd.
  ///
  /// In en, this message translates to:
  /// **'worst {value}'**
  String detailWorstEnd(int value);

  /// No description provided for @detailGroupSummary.
  ///
  /// In en, this message translates to:
  /// **'Grouping ({count, plural, =1{1 arrow} other{{count} arrows}} with position): mean spread {spread} cm · center {bias} cm from the target center.'**
  String detailGroupSummary(int count, String spread, String bias);

  /// No description provided for @shareMenuTooltip.
  ///
  /// In en, this message translates to:
  /// **'Share or copy'**
  String get shareMenuTooltip;

  /// No description provided for @shareWhatsapp.
  ///
  /// In en, this message translates to:
  /// **'Share (WhatsApp)'**
  String get shareWhatsapp;

  /// No description provided for @shareDiscord.
  ///
  /// In en, this message translates to:
  /// **'Share (Discord)'**
  String get shareDiscord;

  /// No description provided for @shareCopyWhatsapp.
  ///
  /// In en, this message translates to:
  /// **'Copy for WhatsApp'**
  String get shareCopyWhatsapp;

  /// No description provided for @shareCopyDiscord.
  ///
  /// In en, this message translates to:
  /// **'Copy for Discord'**
  String get shareCopyDiscord;

  /// No description provided for @shareCopiedWhatsapp.
  ///
  /// In en, this message translates to:
  /// **'Copied for WhatsApp'**
  String get shareCopiedWhatsapp;

  /// No description provided for @shareCopiedDiscord.
  ///
  /// In en, this message translates to:
  /// **'Copied for Discord'**
  String get shareCopiedDiscord;

  /// No description provided for @shareFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t share. Try again.'**
  String get shareFailed;

  /// No description provided for @shareTotal.
  ///
  /// In en, this message translates to:
  /// **'Total: {total}/{max}'**
  String shareTotal(int total, int max);

  /// No description provided for @shareAverage.
  ///
  /// In en, this message translates to:
  /// **'Average per arrow: {average} ({arrows})'**
  String shareAverage(String average, String arrows);

  /// No description provided for @shareTensMisses.
  ///
  /// In en, this message translates to:
  /// **'10+X: {tens} · X: {xs} · Misses: {misses}'**
  String shareTensMisses(int tens, int xs, int misses);

  /// No description provided for @shareByRound.
  ///
  /// In en, this message translates to:
  /// **'By round'**
  String get shareByRound;

  /// No description provided for @shareRoundLine.
  ///
  /// In en, this message translates to:
  /// **'{index}. {distance} · {face}: {total}/{max} (average {average})'**
  String shareRoundLine(
    int index,
    String distance,
    String face,
    int total,
    int max,
    String average,
  );

  /// No description provided for @shareBestWorst.
  ///
  /// In en, this message translates to:
  /// **'⬆️ Best end: {best} · ⬇️ Worst: {worst}'**
  String shareBestWorst(int best, int worst);

  /// No description provided for @shareGrouping.
  ///
  /// In en, this message translates to:
  /// **'Grouping'**
  String get shareGrouping;

  /// No description provided for @shareGroupRound.
  ///
  /// In en, this message translates to:
  /// **'Round {index}: '**
  String shareGroupRound(int index);

  /// No description provided for @shareGroupLine.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 arrow} other{{count} arrows}} · mean spread {spread} cm · center {bias}'**
  String shareGroupLine(int count, String spread, String bias);

  /// No description provided for @shareCentered.
  ///
  /// In en, this message translates to:
  /// **'centered'**
  String get shareCentered;

  /// No description provided for @shareOffCenter.
  ///
  /// In en, this message translates to:
  /// **'{distance} cm towards {direction}'**
  String shareOffCenter(String distance, String direction);

  /// No description provided for @shareDirUp.
  ///
  /// In en, this message translates to:
  /// **'up'**
  String get shareDirUp;

  /// No description provided for @shareDirDown.
  ///
  /// In en, this message translates to:
  /// **'down'**
  String get shareDirDown;

  /// No description provided for @shareDirLeft.
  ///
  /// In en, this message translates to:
  /// **'left'**
  String get shareDirLeft;

  /// No description provided for @shareDirRight.
  ///
  /// In en, this message translates to:
  /// **'right'**
  String get shareDirRight;

  /// No description provided for @unscoredImpactsRecorded.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 impact recorded} other{{count} impacts recorded}}'**
  String unscoredImpactsRecorded(int count);

  /// No description provided for @unscoredMarkOutliers.
  ///
  /// In en, this message translates to:
  /// **'Mark outliers'**
  String get unscoredMarkOutliers;

  /// No description provided for @unscoredMarkOutliersHint.
  ///
  /// In en, this message translates to:
  /// **'Outliers are drawn hollow and don\'t count in the adjusted figures. They are never deleted.'**
  String get unscoredMarkOutliersHint;

  /// No description provided for @unscoredSigmaAll.
  ///
  /// In en, this message translates to:
  /// **'Dispersion σ: {value} (all impacts)'**
  String unscoredSigmaAll(String value);

  /// No description provided for @unscoredSigmaTitle.
  ///
  /// In en, this message translates to:
  /// **'Dispersion σ (1 mrad = 1 cm at 10 m)'**
  String get unscoredSigmaTitle;

  /// No description provided for @unscoredRaw.
  ///
  /// In en, this message translates to:
  /// **'Raw (all impacts): {value}'**
  String unscoredRaw(String value);

  /// No description provided for @unscoredAdjusted.
  ///
  /// In en, this message translates to:
  /// **'Adjusted (no outliers): {value}'**
  String unscoredAdjusted(String value);

  /// No description provided for @unscoredExcluded.
  ///
  /// In en, this message translates to:
  /// **'Excluded: {excluded} of {total} ({percent})'**
  String unscoredExcluded(int excluded, int total, String percent);

  /// No description provided for @unscoredMapStats.
  ///
  /// In en, this message translates to:
  /// **'Mean radius {radius} cm · σ {sigma} cm · center {offset} cm from the target'**
  String unscoredMapStats(String radius, String sigma, String offset);

  /// No description provided for @unscoredTooFew.
  ///
  /// In en, this message translates to:
  /// **'Fewer than {min} impacts: none are excluded.'**
  String unscoredTooFew(int min);

  /// No description provided for @unscoredOutliersExcluded.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 outlier excluded from the adjusted figures} other{{count} outliers excluded from the adjusted figures}}'**
  String unscoredOutliersExcluded(int count);

  /// No description provided for @unscoredLegendOutlier.
  ///
  /// In en, this message translates to:
  /// **'Hollow ring = outlier (excluded from the adjusted figures)'**
  String get unscoredLegendOutlier;

  /// No description provided for @setupTitleScored.
  ///
  /// In en, this message translates to:
  /// **'New scored session'**
  String get setupTitleScored;

  /// No description provided for @setupTitleMode.
  ///
  /// In en, this message translates to:
  /// **'New session: {mode}'**
  String setupTitleMode(String mode);

  /// No description provided for @setupTemplateLabel.
  ///
  /// In en, this message translates to:
  /// **'Quick template'**
  String get setupTemplateLabel;

  /// No description provided for @setupTemplateCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get setupTemplateCustom;

  /// No description provided for @setupNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name (optional)'**
  String get setupNameLabel;

  /// No description provided for @setupModeLabel.
  ///
  /// In en, this message translates to:
  /// **'Mode'**
  String get setupModeLabel;

  /// No description provided for @setupModeShortCompetition.
  ///
  /// In en, this message translates to:
  /// **'Competition'**
  String get setupModeShortCompetition;

  /// No description provided for @setupModeShortTraining.
  ///
  /// In en, this message translates to:
  /// **'Training'**
  String get setupModeShortTraining;

  /// No description provided for @setupModeShortArrowSelection.
  ///
  /// In en, this message translates to:
  /// **'Arrows'**
  String get setupModeShortArrowSelection;

  /// No description provided for @setupModeHintCompetition.
  ///
  /// In en, this message translates to:
  /// **'Scored. Counts towards your results.'**
  String get setupModeHintCompetition;

  /// No description provided for @setupModeHintTraining.
  ///
  /// In en, this message translates to:
  /// **'Only records where each arrow lands; grouping is analyzed without scoring.'**
  String get setupModeHintTraining;

  /// No description provided for @setupModeHintArrowSelection.
  ///
  /// In en, this message translates to:
  /// **'Not scored: records each arrow\'s number and impact so you can pick your best arrows.'**
  String get setupModeHintArrowSelection;

  /// No description provided for @setupBowProfileOptional.
  ///
  /// In en, this message translates to:
  /// **'Bow profile (optional)'**
  String get setupBowProfileOptional;

  /// No description provided for @setupArrowProfileOptional.
  ///
  /// In en, this message translates to:
  /// **'Arrow profile (optional)'**
  String get setupArrowProfileOptional;

  /// No description provided for @setupArrowProfileRequired.
  ///
  /// In en, this message translates to:
  /// **'Arrow profile (required)'**
  String get setupArrowProfileRequired;

  /// No description provided for @setupNoProfile.
  ///
  /// In en, this message translates to:
  /// **'No profile'**
  String get setupNoProfile;

  /// No description provided for @setupCreateProfiles.
  ///
  /// In en, this message translates to:
  /// **'Create equipment profiles'**
  String get setupCreateProfiles;

  /// No description provided for @setupBowTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Bow type'**
  String get setupBowTypeLabel;

  /// No description provided for @setupIndoorTitle.
  ///
  /// In en, this message translates to:
  /// **'Indoor'**
  String get setupIndoorTitle;

  /// No description provided for @setupIndoorHintCompound.
  ///
  /// In en, this message translates to:
  /// **'Compound indoors: only the inner 10 (X) scores 10'**
  String get setupIndoorHintCompound;

  /// No description provided for @setupIndoorHintDefault.
  ///
  /// In en, this message translates to:
  /// **'Shooting in a covered venue (18 / 25 m)'**
  String get setupIndoorHintDefault;

  /// No description provided for @setupRoundsSummary.
  ///
  /// In en, this message translates to:
  /// **'Rounds ({rounds}) · {arrows}'**
  String setupRoundsSummary(int rounds, String arrows);

  /// No description provided for @setupAddRound.
  ///
  /// In en, this message translates to:
  /// **'Add round'**
  String get setupAddRound;

  /// No description provided for @setupRemoveRound.
  ///
  /// In en, this message translates to:
  /// **'Remove round'**
  String get setupRemoveRound;

  /// No description provided for @setupRoundTitle.
  ///
  /// In en, this message translates to:
  /// **'Round {n}'**
  String setupRoundTitle(int n);

  /// No description provided for @setupFaceLabel.
  ///
  /// In en, this message translates to:
  /// **'Target face'**
  String get setupFaceLabel;

  /// No description provided for @setupDistanceLabel.
  ///
  /// In en, this message translates to:
  /// **'Distance'**
  String get setupDistanceLabel;

  /// No description provided for @setupDistanceOfficial.
  ///
  /// In en, this message translates to:
  /// **'{distance}  (official)'**
  String setupDistanceOfficial(String distance);

  /// No description provided for @setupEndsLabel.
  ///
  /// In en, this message translates to:
  /// **'Ends'**
  String get setupEndsLabel;

  /// No description provided for @setupArrowsPerEndLabel.
  ///
  /// In en, this message translates to:
  /// **'Arrows/end'**
  String get setupArrowsPerEndLabel;

  /// No description provided for @setupDecrease.
  ///
  /// In en, this message translates to:
  /// **'Decrease'**
  String get setupDecrease;

  /// No description provided for @setupIncrease.
  ///
  /// In en, this message translates to:
  /// **'Increase'**
  String get setupIncrease;

  /// No description provided for @setupStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get setupStart;

  /// No description provided for @setupErrIndoorTooFar.
  ///
  /// In en, this message translates to:
  /// **'Indoor is only valid for distances of 25 m or less.'**
  String get setupErrIndoorTooFar;

  /// No description provided for @setupErrCompoundTriple.
  ///
  /// In en, this message translates to:
  /// **'With a triple face on compound, turn on \"Indoor\" (inner 10).'**
  String get setupErrCompoundTriple;

  /// No description provided for @setupErrPickArrows.
  ///
  /// In en, this message translates to:
  /// **'Choose the arrow profile you will number.'**
  String get setupErrPickArrows;

  /// No description provided for @setupErrCreateFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t create the session.'**
  String get setupErrCreateFailed;

  /// No description provided for @scoringLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the session'**
  String get scoringLoadFailed;

  /// No description provided for @scoringNotFound.
  ///
  /// In en, this message translates to:
  /// **'Session not found'**
  String get scoringNotFound;

  /// No description provided for @scoringUndoTooltip.
  ///
  /// In en, this message translates to:
  /// **'Undo last arrow'**
  String get scoringUndoTooltip;

  /// No description provided for @scoringEntryKeypad.
  ///
  /// In en, this message translates to:
  /// **'Keypad'**
  String get scoringEntryKeypad;

  /// No description provided for @scoringEntryPosition.
  ///
  /// In en, this message translates to:
  /// **'Position'**
  String get scoringEntryPosition;

  /// No description provided for @scoringRoundHeader.
  ///
  /// In en, this message translates to:
  /// **'Round {n} · {distance} · {face}'**
  String scoringRoundHeader(int n, String distance, String face);

  /// No description provided for @scoringAverage.
  ///
  /// In en, this message translates to:
  /// **'average'**
  String get scoringAverage;

  /// No description provided for @scoringTotalsSub.
  ///
  /// In en, this message translates to:
  /// **'of {max} · {done}/{planned} arrows'**
  String scoringTotalsSub(int max, int done, int planned);

  /// No description provided for @scoringCompoundIndoorNote.
  ///
  /// In en, this message translates to:
  /// **'Compound indoors: only the inner 10 scores 10'**
  String get scoringCompoundIndoorNote;

  /// No description provided for @scoringImpactsProgress.
  ///
  /// In en, this message translates to:
  /// **'{done}/{planned} impacts'**
  String scoringImpactsProgress(int done, int planned);

  /// No description provided for @scoringModeUnscored.
  ///
  /// In en, this message translates to:
  /// **'{mode} · not scored'**
  String scoringModeUnscored(String mode);

  /// No description provided for @scoringModeWithProfile.
  ///
  /// In en, this message translates to:
  /// **'{mode} · {profile}'**
  String scoringModeWithProfile(String mode, String profile);

  /// No description provided for @scoringMeanRadius.
  ///
  /// In en, this message translates to:
  /// **'mean radius'**
  String get scoringMeanRadius;

  /// No description provided for @scoringMeanRadiusOutliers.
  ///
  /// In en, this message translates to:
  /// **'mean radius · {count, plural, =1{1 outlier} other{{count} outliers}}'**
  String scoringMeanRadiusOutliers(int count);

  /// No description provided for @scoringCompletedScored.
  ///
  /// In en, this message translates to:
  /// **'Session complete: {total}/{max}'**
  String scoringCompletedScored(int total, int max);

  /// No description provided for @scoringCompletedUnscored.
  ///
  /// In en, this message translates to:
  /// **'Session complete: {count, plural, =1{1 impact} other{{count} impacts}}'**
  String scoringCompletedUnscored(int count);

  /// No description provided for @scoringViewRanking.
  ///
  /// In en, this message translates to:
  /// **'View arrow ranking'**
  String get scoringViewRanking;

  /// No description provided for @scoringViewSummary.
  ///
  /// In en, this message translates to:
  /// **'View summary and share'**
  String get scoringViewSummary;

  /// No description provided for @entryTapPrompt.
  ///
  /// In en, this message translates to:
  /// **'Tap the target where the arrow landed'**
  String get entryTapPrompt;

  /// No description provided for @entryComputed.
  ///
  /// In en, this message translates to:
  /// **'Calculated'**
  String get entryComputed;

  /// No description provided for @entryCorrected.
  ///
  /// In en, this message translates to:
  /// **'Corrected (was {value})'**
  String entryCorrected(String value);

  /// No description provided for @entryConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get entryConfirm;

  /// No description provided for @entryConfirmImpact.
  ///
  /// In en, this message translates to:
  /// **'Confirm impact'**
  String get entryConfirmImpact;

  /// No description provided for @entryConfirmArrow.
  ///
  /// In en, this message translates to:
  /// **'Confirm arrow {n}'**
  String entryConfirmArrow(int n);

  /// No description provided for @entryPickArrowNumber.
  ///
  /// In en, this message translates to:
  /// **'Choose the arrow number'**
  String get entryPickArrowNumber;

  /// No description provided for @targetSpot.
  ///
  /// In en, this message translates to:
  /// **'Spot {n}'**
  String targetSpot(int n);

  /// No description provided for @targetSemantics.
  ///
  /// In en, this message translates to:
  /// **'{face} target. Tap where the arrow landed.'**
  String targetSemantics(String face);

  /// No description provided for @targetImpactMapEmpty.
  ///
  /// In en, this message translates to:
  /// **'Impact map with no positioned arrows'**
  String get targetImpactMapEmpty;

  /// No description provided for @targetImpactMapSummary.
  ///
  /// In en, this message translates to:
  /// **'Impact map: {arrows}, mean dispersion {radius} centimeters'**
  String targetImpactMapSummary(String arrows, String radius);

  /// No description provided for @keypadMiss.
  ///
  /// In en, this message translates to:
  /// **'Miss'**
  String get keypadMiss;

  /// No description provided for @keypadInnerTen.
  ///
  /// In en, this message translates to:
  /// **'Inner 10'**
  String get keypadInnerTen;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
