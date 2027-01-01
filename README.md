# Les Cayes

Flutter frontend for an interactive social media mobile app.

The app opens on a login page that asks for a username or email and password, or Google and Apple sign-in through the [jacmel](https://github.com/Cameron-Paul99/jacmel) backend. **Create an account** offers Google, Apple, or email signup. Email signup uses the profile form for email, username, password, and birth date. After a first Google or Apple sign-in, a separate page asks for a username and birth date. The five-tab shell (`Feed`, `Discover`, `Create`, `Activity`, `Profile`) is shown after login or account creation.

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

1. The login page accepts a username or email and password.
2. Google and Apple login use jacmel: `GET /auth/providers`, then `GET /auth/{google|apple}/login?format=json`.
3. On Android and iOS, the app opens the provider URL in a WebView.
4. jacmel finishes the provider callback and returns the verified identity JSON.
5. If that Google or Apple identity already has a local account, the app signs the user in. Otherwise a separate page asks for a username and birth date.
6. **Create an account** offers Google, Apple, or email. Email signup collects email, username, password, and birth date. After Google or Apple create-account, the same username and birth date page is shown.
7. The app keeps created accounts in memory so the user can log back in with username or email and password. jacmel does not persist accounts or issue an account session yet.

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
  screens/                  Login, signup chooser, email profile form, social profile page, OAuth WebView, and app shell
android/                    Android host project
ios/                        iOS host project
web/                        Web host project
test/                       Widget and API tests
```
