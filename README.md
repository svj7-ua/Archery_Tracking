<div align="center">

<img src="android/app/src/main/res/mipmap-xxxhdpi/ic_launcher.png" width="96" alt="Archery Tracker logo">

# Archery Tracker

**Score your archery sessions, see how your arrows group, and find out which bow setup and which arrows shoot best.**

Built with Flutter · Works offline · English and Spanish · Light and dark

</div>

<table>
  <tr>
    <td><img src="docs/screenshots/home.png" alt="Home screen with recent totals and the session list"></td>
    <td><img src="docs/screenshots/scoring.png" alt="Scorecard with the arrow keypad"></td>
    <td><img src="docs/screenshots/position-entry.png" alt="Placing an arrow on the target with the magnifier"></td>
    <td><img src="docs/screenshots/session-detail.png" alt="Session summary with score distribution and impact map"></td>
  </tr>
  <tr>
    <td align="center">Home</td>
    <td align="center">Keypad scoring</td>
    <td align="center">Scoring on the target</td>
    <td align="center">Session summary</td>
  </tr>
  <tr>
    <td><img src="docs/screenshots/progress.png" alt="Chart of average score per arrow over time"></td>
    <td><img src="docs/screenshots/equipment-comparison.png" alt="Grouping compared between two bow profiles"></td>
    <td><img src="docs/screenshots/arrow-ranking.png" alt="Ranking of numbered arrows by how tightly they group"></td>
    <td><img src="docs/screenshots/home-dark.png" alt="Home screen in dark mode"></td>
  </tr>
  <tr>
    <td align="center">Progress</td>
    <td align="center">Equipment comparison</td>
    <td align="center">Arrow ranking</td>
    <td align="center">Dark mode</td>
  </tr>
</table>

<sub>Screenshots taken on an Android emulator with made-up data.</sub>

## What it does

- **Three ways to shoot.** *Competition* keeps score. *Training* records only where arrows land. *Best arrow selection* also records which numbered arrow made each hole.
- **Two ways to enter arrows.** Use a keypad, or tap the target: a magnifier appears above your finger and the app works out the score.
- **World Archery targets and rounds.** 122, 80, 60 and 40 cm faces, including the reduced 80 cm and the triple 40 cm, from 18 to 90 m, with templates for common rounds.
- **Statistics.** Score distribution, impact maps, progress over time, and filters by date, distance, target, bow and arrows.
- **Equipment profiles.** Save your bows and arrow sets, then compare how tightly each one groups.
- **Elimination matches.** Practise set or cumulative matches against a simulated opponent with five levels, from beginner to Olympic.
- **Sharing and backup.** Send a formatted summary to WhatsApp or Discord, and export or import everything as JSON.

## How it works

### Scoring

A tap on the target is stored as a position in centimetres from the centre, and the score is calculated from the ring sizes of that face. An arrow touching a line gets the higher value, so the shaft's thickness is taken into account. For compound bows indoors, only the inner 10 counts as 10. You can correct the result before confirming.

Each arrow is saved as soon as it is entered, so an interrupted session can be resumed.

### Statistics

Groups shot at different distances can't be compared in centimetres, so the app also measures them as an angle, in milliradians (1 mrad is 1 cm at 10 m).

| Question | Method |
| --- | --- |
| How tight is my group? | Radial standard deviation around the group's own centre, so aiming off-centre doesn't count as spread |
| Is one bow or arrow set really better? | Pooled spread with an 80% interval. Fewer than 20 shots or 2 sessions is reported as not enough data |
| Was that shot a fluke? | Outlier detection based on the median absolute deviation. Training only, and results are shown with and without the outliers |
| Which arrows should I compete with? | Each arrow is ranked by its spread. Small samples are pulled towards the set's average, so a few lucky shots can't win |

### Architecture

```mermaid
flowchart LR
    UI["features/ + ui/<br>screens and design system"] --> P["providers.dart<br>Riverpod state"]
    P --> R["data/<br>repository"]
    R --> DB[("SQLite<br>via Drift")]
    UI --> D["domain/<br>scoring, matches, statistics"]
    R --> D
```

- **The rules are plain Dart.** Scoring, matches and statistics live in `lib/domain`, apart from the screens and the database, so they can be tested without running the app.
- **History doesn't change when equipment does.** Each session stores a copy of the bow and arrow profiles it used. Editing a profile later leaves past results as they were.
- **Sessions are stored as JSON inside SQLite.** The model can gain fields without a database migration.

```
lib/
├── domain/      scoring rules, targets, matches, statistics
├── data/        database, repository, backup import and export
├── features/    screens, one folder per area
├── ui/          theme, icons, logo, shared widgets
├── widgets/     target drawing
├── l10n/        translations
└── settings/    theme and language preferences
test/            unit and widget tests
```

**Built with** Flutter, Riverpod, go_router, Drift (SQLite), fl_chart and share_plus.

## Build and run

Android is the platform the app is developed and tested on. The iOS and Windows targets are set up but not tested yet.

### Requirements

- [Flutter](https://docs.flutter.dev/get-started/install) with Dart 3.14.3 or newer (developed with Flutter 3.50.3)
- Android Studio with the Android SDK and its *Command-line Tools*
- Accepted Android licences: `flutter doctor --android-licenses`

Run `flutter doctor` to check your setup.

### Run it

Connect a phone with USB debugging turned on, or start an emulator, then:

```sh
git clone https://github.com/svj7-ua/Archery_Tracking.git
cd Archery_Tracking
flutter pub get
flutter run
```

### Build an APK

```sh
flutter build apk --release
```

The file is written to `build/app/outputs/flutter-apk/app-release.apk`. Copy it to your phone, open it, and allow installs from unknown sources when Android asks. It is signed with the debug key, which is fine for installing it yourself but not for publishing on Google Play.

### Other platforms

| Platform | Command | Needs |
| --- | --- | --- |
| Windows | `flutter run -d windows` | Visual Studio with the C++ desktop workload, and Windows Developer Mode |
| iOS | `flutter build ios` | A Mac with Xcode |

## Development

```sh
flutter analyze
flutter test
```

Generated code is already in the repository. Regenerate it only after changing its source:

| After changing | Run |
| --- | --- |
| `lib/data/database.dart` | `dart run build_runner build` |
| `lib/l10n/src/*.json` | `dart run tool/merge_arb.dart`, then `flutter gen-l10n` |
| `lib/ui/logo.dart` | `flutter test tool/generate_icons_test.dart` |

## License

[PolyForm Strict 1.0.0](LICENSE). You can read the code and use the app for non-commercial purposes, but you can't redistribute it, modify it or build on it. This is not an open source license.
