# Math Rush

A fast, offline mental-math game for Android, built with **Flutter** and **Dart** by **anishxtech**.

Answer as many arithmetic questions as you can before the clock runs out: +10 for a correct
answer, −5 for a wrong one, with streaks, three game modes and three difficulty levels.

---

## Features

- **3 game modes:** Quick Play (30 s), Time Challenge (60 s) and Practice (no timer)
- **3 difficulties:** Easy (+ −, 1–20), Medium (+ − ×, 1–50), Hard (+ − × ÷, 1–100)
- Numbers get bigger as your score rises
- Four unique options per question, exactly one correct
- Division always comes out to a whole number
- Score, streak, countdown bar, and green/red answer animations
- Pause, resume and restart. The game also pauses when the app goes to the background.
- Results show accuracy and best streak, with confetti for a new high score
- A separate high score for each mode and difficulty, saved on the phone
- Settings for sound, vibration, light/dark/system theme and resetting high scores
- Generated sound effects, a 3-2-1 countdown, and a How to Play screen on first launch
- Works 100% offline: no ads, no accounts, no backend

## Tech stack

| Tool | Used for |
|---|---|
| Flutter 3.41 / Dart 3.11 | UI and game logic |
| Material 3 | Design system (colors, buttons, cards) |
| `shared_preferences` | Saving settings and high scores on the device |
| Android SDK + Gradle (Kotlin DSL) | Building the APK and AAB |
| `adb` | Installing on a phone or emulator |
| `keytool` (JDK) | Creating the release upload key |
| Python + Pillow | Generating the app icon and store graphics (`tool/generate_icons.py`) |
| Python `wave` | Generating sound effects (`tool/generate_sounds.py`) |
| Kotlin + SoundPool | Playing sounds natively through a platform channel |
| GitHub Pages | Hosting the privacy policy |

## Project structure

```
lib/
├── main.dart                     # App entry point, theme switching
├── models/
│   ├── game_config.dart          # GameMode, Difficulty, GameResult
│   └── question.dart             # A single math question
├── services/
│   ├── question_generator.dart   # Random questions and answer options
│   ├── storage_service.dart      # SharedPreferences + ChangeNotifier
│   ├── game_feedback.dart        # Sound and haptics
│   └── sound_service.dart        # Platform channel to Android SoundPool
├── theme/
│   └── app_theme.dart            # Light/dark Material 3 themes
├── widgets/
│   ├── answer_button.dart        # Animated answer tile
│   └── gradient_background.dart  # Reusable screen background
└── screens/
    ├── home_screen.dart
    ├── game_screen.dart
    ├── result_screen.dart
    ├── how_to_play_screen.dart
    └── settings_screen.dart
test/
├── question_generator_test.dart  # Unit tests
└── app_flow_test.dart            # Widget tests
tool/generate_icons.py            # Icon and store graphic generator
tool/generate_sounds.py           # Sound effect generator (WAV)
android/.../MainActivity.kt       # Native SoundPool player
docs/privacy-policy.html          # Privacy policy (GitHub Pages)
store/                            # Play Store icon and feature graphic
```

## Run it

```bash
flutter pub get
flutter devices          # an emulator or USB-connected phone must be listed
flutter run              # debug with hot reload (press r to reload, q to quit)
flutter run --release    # real performance
```

### Connect an Android phone
1. **Settings → About phone →** tap **Build number** 7 times.
2. **Developer options →** turn on **USB debugging**.
3. Plug in the USB cable and tap **Allow** on the phone.
4. Run `flutter devices`. Your phone should be listed.

### Quality checks
```bash
dart format lib test
flutter analyze
flutter test
```

## Release build (Play Store)

1. Create an upload key once, and keep it out of the project and out of git:
   ```bash
   keytool -genkeypair -v -keystore C:/Users/<you>/keys/mathrush-upload-keystore.jks ^
     -keyalg RSA -keysize 2048 -validity 10000 -alias upload
   ```
2. Create `android/key.properties`. It is git-ignored, so never commit it:
   ```properties
   storePassword=<your password>
   keyPassword=<your password>
   keyAlias=upload
   storeFile=C:/Users/<you>/keys/mathrush-upload-keystore.jks
   ```
3. Build:
   ```bash
   flutter build appbundle --release   # → build/app/outputs/bundle/release/app-release.aab
   flutter build apk --release         # → build/app/outputs/flutter-apk/app-release.apk
   ```
4. Increase `version:` in `pubspec.yaml` (for example `1.0.1+2`) before every new upload.

---

## 🎓 Learn Flutter from this project, one commit at a time

This repository's history is written as a **step-by-step course**. Each commit adds one idea,
and its message explains *what* was added and *which concepts* it teaches.

### How to study it

```bash
git log --oneline --reverse        # see every step, oldest first
git show <commit-hash>             # read one step: message + code diff
git checkout <commit-hash>         # jump to that step and explore the code
git checkout main                  # come back to the finished app
```

Suggested routine for each step: read the commit message, read the diff, then
change something small yourself and run `flutter run` to see what happens.

### The learning path

| # | Step | You learn |
|---|---|---|
| 1 | Initial Flutter scaffold | `flutter create`, project layout, `pubspec.yaml`, Android folder |
| 2 | App name & portrait lock | `AndroidManifest.xml`, labels, screen orientation |
| 3 | Add `shared_preferences` | `flutter pub add`, dependencies, `pubspec.lock` |
| 4 | App theme | `ThemeData`, Material 3, `ColorScheme.fromSeed`, light/dark, gradients |
| 5 | Game config models | Enhanced `enum`s with fields, immutable classes, `const`, getters |
| 6 | Question model | Simple data classes, string interpolation |
| 7 | Question generator | `dart:math` `Random`, `switch` expressions/statements, `Set` for uniqueness, `late` |
| 8 | Unit tests | `flutter_test`, `group`/`test`/`expect`, matchers, seeded randomness |
| 9 | Storage service | `async`/`await`, `Future`, SharedPreferences, singletons, `ChangeNotifier` |
| 10 | Feedback service | Platform services: `HapticFeedback`, `SystemSound` |
| 11 | Gradient background widget | `StatelessWidget`, composition, reusable widgets |
| 12 | Answer button widget | Implicit animations (`AnimatedContainer`, `AnimatedScale`, `AnimatedOpacity`), records, `InkWell`, `Semantics` |
| 13 | Settings screen | `ListenableBuilder`, `SwitchListTile`, `SegmentedButton`, dialogs, `SnackBar`, `context.mounted` |
| 14 | Game & result screens | `StatefulWidget` lifecycle, `Timer`, `Stopwatch`, `WidgetsBindingObserver`, `PopScope`, `Navigator`, `AnimatedSwitcher`, `CustomPainter` |
| 15 | Home screen & `main.dart` | `main()`, `runApp`, `MaterialApp`, theme mode, `SystemChrome`, layouts |
| 16 | Widget tests | `testWidgets`, `pumpWidget`, `tap`, `pump`/`pumpAndSettle`, finders |
| 17 | Launcher icon | Android mipmaps, adaptive icons, generating images with Python/Pillow |
| 18 | Play Store graphics | Store listing assets |
| 19 | Release signing | Gradle Kotlin DSL, `signingConfigs`, `key.properties`, keeping secrets out of git |
| 20 | This README | Documenting a project |
| 21 | Honest score popup | Computing a delta, nested conditional expressions |
| 22 | Sound effects | Platform channels (Dart ↔ Kotlin), SoundPool, `res/raw`, generating audio |
| 23 | 3-2-1 countdown | Chaining timers, blocking input, replaying animations with keys |
| 24 | How to Play screen | First-run flags, `addPostFrameCallback`, data-driven lists |
| 25 | Privacy policy | Play Store policy, release manifest, GitHub Pages |
| 26 | Version 1.0.1 | `version: name+code` in pubspec, preparing an update |

---

Developed by **anishxtech**
