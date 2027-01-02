import 'dart:convert';

import 'package:les_cayes/auth/auth_exception.dart';
import 'package:les_cayes/auth/auth_identity.dart';

/// Helpers for reading the jacmel OAuth callback payload.
abstract final class OAuthCallback {
  static String? redirectUri(Uri authorizationUrl) {
    final redirect = authorizationUrl.queryParameters['redirect_uri'];
    if (redirect == null || redirect.isEmpty) {
      return null;
    }
    return redirect;
  }

  static bool matchesRedirect(String currentUrl, String redirectUri) {
    return currentUrl.startsWith(redirectUri);
  }

  static AuthIdentity parseIdentity(String rawBody) {
    final body = rawBody.trim();
    if (body.isEmpty) {
      throw const AuthException('Login callback returned an empty response');
    }

    late final Object? decoded;
    try {
      decoded = jsonDecode(body);
    } on FormatException {
      throw const AuthException(
        'Login callback returned an unexpected response',
      );
    }

    if (decoded is! Map<String, dynamic>) {
      throw const AuthException(
        'Login callback returned an unexpected response',
      );
    }

    final error = decoded['error'];
    if (error is String && error.isNotEmpty) {
      throw AuthException(error);
    }

    try {
      return AuthIdentity.fromJson(decoded);
    } on FormatException catch (error) {
      throw AuthException(error.message);
    }
  }

  /// WebView JavaScript results are often JSON-encoded strings.
  static String unwrapJavaScriptResult(Object? result) {
    if (result == null) {
      return '';
    }
    final text = result.toString();
    if (text.length >= 2 && text.startsWith('"') && text.endsWith('"')) {
      try {
        final decoded = jsonDecode(text);
        if (decoded is String) {
          return decoded;
        }
      } on FormatException {
        return text.substring(1, text.length - 1);
      }
    }
    return text;
  }
}
