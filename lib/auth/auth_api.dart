import 'dart:convert';

import 'package:http/http.dart' as http;

import 'package:les_cayes/auth/auth_client.dart';
import 'package:les_cayes/auth/auth_config.dart';
import 'package:les_cayes/auth/auth_exception.dart';
import 'package:les_cayes/auth/auth_identity.dart';

/// Client for jacmel Google and Apple login endpoints.
class AuthApi implements AuthClient {
  AuthApi({http.Client? client, String? baseUrl})
    : _client = client ?? http.Client(),
      _baseUrl = _normalizeBaseUrl(baseUrl ?? AuthConfig.apiBaseUrl);

  final http.Client _client;
  final String _baseUrl;

  Uri get _root => Uri.parse(_baseUrl);

  @override
  Future<AuthProviders> fetchProviders() async {
    final response = await _get(_root.replace(path: '/auth/providers'));
    return AuthProviders.fromJson(_decodeMap(response));
  }

  @override
  Future<Uri> startLogin(String provider) async {
    final uri = _root.replace(
      path: '/auth/$provider/login',
      queryParameters: const {'format': 'json'},
    );
    final response = await _get(uri);
    final body = _decodeMap(response);
    final authorizationUrl = body['authorization_url'] as String?;
    if (authorizationUrl == null || authorizationUrl.isEmpty) {
      throw const AuthException(
        'Login service did not return an authorization URL',
      );
    }
    return Uri.parse(authorizationUrl);
  }

  Future<http.Response> _get(Uri uri) async {
    late final http.Response response;
    try {
      response = await _client.get(
        uri,
        headers: const {'Accept': 'application/json'},
      );
    } on Exception {
      throw AuthException('Could not reach the login service at $_baseUrl');
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return response;
    }

    throw AuthException(_errorMessage(response));
  }

  Map<String, dynamic> _decodeMap(http.Response response) {
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
    } on FormatException {
      // Fall through to the shared error below.
    }
    throw const AuthException('Login service returned an unexpected response');
  }

  String _errorMessage(http.Response response) {
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) {
        final error = decoded['error'];
        if (error is String && error.isNotEmpty) {
          return error;
        }
      }
    } on FormatException {
      // Use the status fallback below.
    }
    return 'Login request failed (${response.statusCode})';
  }

  static String _normalizeBaseUrl(String value) {
    if (value.endsWith('/')) {
      return value.substring(0, value.length - 1);
    }
    return value;
  }
}
