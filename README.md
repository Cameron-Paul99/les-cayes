# Les Cayes

Flutter frontend for an interactive social media mobile app.

The app opens on a login page that uses the [jacmel](https://github.com/Cameron-Paul99/jacmel) backend for Google and Apple sign-in. Users can also create an account with email, username, password, and birth date. After Google or Apple returns a verified identity, those details are used to prefill the create-account page. The five-tab shell (`Feed`, `Discover`, `Create`, `Activity`, `Profile`) is shown after the profile is created.

## Requirements

- [Flutter](https://docs.flutter.dev/get-started/install) 3.50 or newer
- Dart 3.14 or newer
- The jacmel backend running locally, with Google and/or Apple credentials set
- Android Studio / Android SDK to run on Android
- Xcode to run on iOS
- Chrome to run on the web

## Setup

```bash
flutter pub get
flutter doctor
```

Start jacmel from that repository:

```bash
go run ./cmd/server
```

By default the app talks to `http://127.0.0.1:8080`. Override the backend URL with:

```bash
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8080
```

Use `10.0.2.2` on the Android emulator so the app can reach a backend on the host machine.

## Login flow

1. `GET /auth/providers` decides which buttons are available.
2. `GET /auth/{google|apple}/login?format=json` returns `authorization_url`.
3. On Android and iOS, the app opens that URL in a WebView.
4. jacmel finishes the provider callback and returns the verified identity JSON.
5. The app opens the create-account page and prefills email and a suggested username from the verified identity.
6. The user finishes the account with email, username, password, and birth date.
7. The app keeps the created account in memory for the current session. jacmel does not persist accounts or issue an account session yet.

Users can also open **Create an account** from the login page and fill the same fields without Google or Apple.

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
  main.dart                 App entry point
  app.dart                  MaterialApp, theme, and auth gate
  auth/                     jacmel login client and session
  theme/app_theme.dart      Light and dark Material 3 theme
  screens/                  Login, create account, OAuth WebView, and app shell
android/                    Android host project
ios/                        iOS host project
web/                        Web host project
test/                       Widget and API tests
```
