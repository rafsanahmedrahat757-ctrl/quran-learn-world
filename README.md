# Quran Learn World

An original, multilingual Quran learning app for beginners — learn to read
the Quran step by step in **Bangla, English, Urdu, Hindi, Indonesian or
Arabic**.

- **App name:** Quran Learn World
- **Package ID:** `com.md.quranlearn.world`
- **Version:** 1.0.0+1
- **Platform:** Android (Flutter)

## What the app does

- **27 structured lessons in 4 parts**
  - Part 1 (Lessons 1–9): Arabic letters, their sounds, joining letters
  - Part 2 (Lessons 10–16): Harakat — Fatha, Damma, Kasra, Tanween, Sukoon,
    Shaddah, Madd
  - Part 3 (Lessons 17–22): Tajweed rules — Izhar, Idgham, Iqlab, Ikhfa,
    Meem Saakin, Qalqalah & Ghunnah (simple original explanations)
  - Part 4 (Lessons 23–27): Practice reading — Surah Al-Fatiha, Al-Ikhlas,
    Al-Falaq & An-Nas, plus revision and a final quiz
- **6 UI languages** with a language selector on the home screen. Every
  lesson title and explanation is translated into all 6 languages.
- **Audio pronunciation** via the phone's built-in text-to-speech
  (`flutter_tts`, Arabic `ar-SA`, slow speed). No audio files are bundled.
  If the phone has no Arabic voice installed, the app shows a friendly note
  instead of crashing.
- **Progress tracking** saved on the phone with `shared_preferences` —
  completed lessons, progress bar (x / 27), and a Continue button.
- **5-question quiz** at the end, with a score screen.
- **Settings:** change language, reset progress.
- Clean, original Material 3 design (green/teal theme, large Arabic text).

## Project layout

```text
lib/
  main.dart                 App entry, theme, locales
  app_state.dart            Shared state (language, progress, TTS)
  models/models.dart        AppLanguage, Lesson, QuizQuestion
  data/translations.dart    UI strings in 6 languages + part titles
  data/lessons_data.dart    All 27 lessons + 5 quiz questions (original text)
  services/progress_service.dart   SharedPreferences persistence
  services/tts_service.dart        flutter_tts wrapper (ar-SA)
  screens/                  Home, Lessons, LessonDetail, Quiz, Settings
  widgets/language_selector.dart
test/data_test.dart          Tests: 27 lessons, 6 languages, quiz validity
android/                    Android app, applicationId com.md.quranlearn.world
```

## How to build

Requirements: Flutter 3.22+ (stable), Android SDK + Java 17 for the APK.

```bash
cd quran-app
flutter pub get
flutter analyze
flutter test
flutter run                       # on a connected phone / emulator
flutter build apk --release       # → build/app/outputs/flutter-apk/app-release.apk
flutter build appbundle --release # → build/app/outputs/bundle/release/app-release.aab
```

For a Play Store release build, create your own upload keystore and add
signing config — see `android/app/build.gradle.kts` (the release build
currently uses the debug signing config as a placeholder, which must be
replaced before publishing).

### Easiest way to get a test APK

Push this folder to GitHub. The included workflow
(`.github/workflows/build.yml`) runs `flutter analyze` and `flutter test`,
then builds a debug APK and debug AAB on every push to `main` and uploads
them as artifacts you can download and install on a phone.

## Play Store publishing checklist

1. Create the app in Google Play Console (package `com.md.quranlearn.world`).
2. Build a signed release AAB (`flutter build appbundle --release`).
3. Upload the AAB, fill in the store listing (title, short/long description,
   screenshots, feature graphic, privacy policy URL).
4. Complete the content rating questionnaire, data safety form, and
   target-audience declaration (the app is educational, no ads in v1).
5. Roll out to internal testing first, then production.

## Copyright note

This app is **100% original**. Its name, design, lesson text, explanations
and quiz questions were written fresh for this project. Nothing was copied
from the "Learn Quran in 27 Hours" app or any other app, book or website.

The only scripture included is the Quranic Arabic text itself (Surah
Al-Fatiha, Al-Ikhlas, Al-Falaq, An-Nas), which is public-domain scripture.
All explanations of that text are short, simple summaries written by us —
no copyrighted translation was used. No recitation audio is bundled; the
Listen button uses the phone's own text-to-speech voice.

## License

All original lesson content in this repository is the work of this project.
Do not copy lesson text from other Quran learning apps into this project.

The source code is released under the MIT License (see the LICENSE file).
The lesson text, explanations, translations, quiz questions and any audio or
images are not covered by the MIT License.
