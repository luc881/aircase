# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Commands

```bash
# Run the app (choose a target device)
flutter run

# Run on a specific platform
flutter run -d windows
flutter run -d chrome

# Analyze / lint
flutter analyze

# Run all tests
flutter test

# Run a single test file
flutter test test/widget_test.dart

# Get/update dependencies
flutter pub get
flutter pub upgrade

# Build
flutter build apk          # Android
flutter build ios          # iOS
flutter build windows      # Windows
flutter build web          # Web
```

## Architecture

**Entry point**: `lib/main.dart` sets up `MaterialApp` with the Poppins theme and seeds the color scheme from `#1565C0`. Home is `SplashScreen`.

**Screens** live in `lib/screens/`, one file per screen (snake_case filenames, PascalCase classes). Current screens:
- `splash_screen.dart` — logo + INICIA SESIÓN → `LoginScreen`, REGISTRO → (TODO)
- `login_screen.dart` — email + password (show/hide toggle) + Entrar + Registrarme

**Brand constants** (repeated inline in each screen — no global theme file yet):
- Primary blue: `Color(0xFF1565C0)`
- Secondary blue: `Color(0xFF0097A7)`
- Teal accent: `Color(0xFF00BCD4)`
- Font: Poppins via `GoogleFonts.poppins()` / `GoogleFonts.poppinsTextTheme()`

**Backend**: Firebase packages are in `pubspec.yaml` but `Firebase.initializeApp()` has not been added to `main()` yet. It must be called (with `WidgetsFlutterBinding.ensureInitialized()`) before `runApp` once `google-services.json` / `GoogleService-Info.plist` are configured.
- `firebase_auth` — authentication
- `cloud_firestore` — data storage

**Assets**: SVG logo at `assets/images/aircare_logo.svg`, rendered with `SvgPicture.asset(...)`. New images go under `assets/images/` (already declared in `pubspec.yaml`).

**Lint**: `flutter_lints` via `analysis_options.yaml`; run `flutter analyze`. Suppress per-file with `// ignore_for_file: rule_name`.

**Target platforms**: Android, iOS, macOS, Linux, Windows, Web.
