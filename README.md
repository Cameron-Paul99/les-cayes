# Les Cayes

Flutter frontend for an interactive social media mobile app.

This repository currently contains the initial Flutter project setup: Android, iOS, and web targets, a Material 3 theme, and a five-tab shell (`Feed`, `Discover`, `Create`, `Activity`, `Profile`).

## Requirements

- [Flutter](https://docs.flutter.dev/get-started/install) 3.50 or newer
- Dart 3.14 or newer
- Android Studio / Android SDK to run on Android
- Xcode to run on iOS
- Chrome to run on the web

## Setup

```bash
flutter pub get
flutter doctor
```

## Run

```bash
# Connected device or emulator
flutter run

# Web
flutter run -d chrome
```

## Test and analyze

```bash
flutter analyze
flutter test
```

## Project layout

```
lib/
  main.dart              App entry point
  app.dart               MaterialApp, theme, and home
  theme/app_theme.dart   Light and dark Material 3 theme
  screens/               Navigation shell and placeholder tabs
android/                 Android host project
ios/                     iOS host project
web/                     Web host project
test/                    Widget tests
```
