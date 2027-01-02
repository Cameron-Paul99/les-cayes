/// Backend connection settings for jacmel login.
abstract final class AuthConfig {
  /// Override with `--dart-define=API_BASE_URL=http://10.0.2.2:8080`.
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://127.0.0.1:8080',
  );
}
