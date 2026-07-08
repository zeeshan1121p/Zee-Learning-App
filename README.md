# Zeeshan Academy 🎓 — Flutter Android App

**زیشان اکیڈمی** — AI English learning app for Urdu-speaking students (Class 5–12).

Full Flutter conversion of the React + Vite web app. Every feature is preserved:

- Welcome & onboarding (name + class selection)
- 6-question diagnostic test with CEFR level detection (A1/A2/B1) and weakness detection
- Personalised roadmap: XP ⚡, coins 🪙, streak 🔥, progress %, next milestone
- Gated **10-step lesson engine**: Intro → اردو Explanation → English Explanation → Formula → Examples → Practice → AI Challenge → Mastery Quiz → Writing → Mastery
- Adaptive difficulty engine (3 wrong in a row → easier; 5 right in a row → harder)
- Live **AI-generated challenge questions** (Claude)
- Mastery quiz with pass mark, retries, and auto-lowered difficulty after 3 failed attempts
- **AI writing correction** with score, corrected version, and bilingual (English + اردو) mistake explanations
- Confetti mastery celebration, +120 XP / +30 coins / streak rewards
- Spaced repetition schedule (1 → 3 → 7 → 15 → 30 → 60 → 90 days)
- **Ustad AI** floating chat teacher with full student-profile memory
- Text-to-speech 🔊 on explanations and examples
- Dark glassmorphism design, Sora/Inter fonts, Nastaliq Urdu script

**Improvements over the web version:**
- ✅ Progress is saved on the device (`shared_preferences`) — closing the app no longer loses XP, level, or lessons
- ✅ Offline mode: all 3 lessons work with no internet; only AI features need a connection (with friendly error handling)
- ✅ Clean architecture: `core / data / services / state / widgets / screens`
- ✅ Provider state management, Material 3, Android 8+ (minSdk 26)
- ❌ No Firebase — none is needed; the AI goes through your own secure Vercel backend

---

## 1. One-time setup (do these once)

1. Install **Flutter**: https://docs.flutter.dev/get-started/install (choose Windows/Mac, follow the steps, run `flutter doctor` until it's happy)
2. Install **Android Studio** (Flutter's installer guide covers this — it provides the Android SDK)

## 2. Prepare the project (in order — step 2 is important!)

```bash
# 1) Unzip this project, then open a terminal inside the folder
cd zeeshan_academy

# 2) REQUIRED: let Flutter generate the remaining platform files
#    (gradle wrapper, local.properties, etc). It will NOT overwrite
#    the app code — it only adds what is missing.
flutter create .

# 3) Get the packages
flutter pub get
```

## 3. Connect your backend (1 line to edit)

Open **`lib/core/config.dart`** and replace:

```dart
static const String backendUrl = "https://YOUR-PROJECT.vercel.app";
```

with your real Vercel URL (the same website you already deployed — the app reuses its secure `/api/chat`, so your Anthropic API key stays hidden on the server and is never inside the APK).

The app runs fine without this — only the AI features (Ustad chat, AI challenge, writing correction) will show a friendly "not configured" message.

## 4. Run & build

```bash
# Run on a connected phone or emulator
flutter run

# Optional: run the included unit tests (adaptive engine, levels, rewards)
flutter test

# Build the APK (for sharing/testing)
flutter build apk

# Build the App Bundle (for the Play Store)
flutter build appbundle
```

Note: on the very first launch with internet, the app downloads its fonts (Sora, Inter, Noto Nastaliq Urdu) once and caches them. Without internet it still works with the system font.

The APK appears at `build/app/outputs/flutter-apk/app-release.apk`.

## 5. Play Store notes

- Before uploading, create a **real signing key** (the project currently signs release builds with the debug key so `flutter build apk` works out of the box). Guide: https://docs.flutter.dev/deployment/android#signing-the-app
- Upload the `.aab` from `flutter build appbundle`, not the APK.
- `playstore_icon_512.png` (included in the project root) is your 512×512 store listing icon.
- Since your audience includes children, Google will ask for a privacy policy URL and the child-safety/target-audience forms in Play Console.

## If the build shows any error

Copy the full error message and paste it to Claude — the fix is usually one or two lines.

## Project structure

```
lib/
  core/       config.dart (backend URL) · theme.dart (design system)
  data/       models.dart · curriculum.dart (all lessons + diagnostic)
  services/   ai_service.dart · tts_service.dart · storage_service.dart
  state/      app_state.dart (Provider: profile, adaptive engine, rewards)
  widgets/    common.dart (buttons, MCQ, confetti) · ustad_chat.dart
  screens/    main_screens.dart (welcome/diagnostic/results/roadmap)
              lesson_screen.dart (10-step lesson engine)
  main.dart
android/      Full Android project (minSdk 26, splash, icons, manifest)
```
