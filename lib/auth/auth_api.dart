import 'dart:convert';

import 'package:http/http.dart' as http;

import 'package:les_cayes/auth/auth_client.dart';
import 'package:les_cayes/auth/auth_config.dart';
import 'package:les_cayes/auth/auth_exception.dart';
import 'package:les_cayes/auth/auth_identity.dart';
import 'package:les_cayes/auth/user_account.dart';

/// Client for jacmel login, signup, and profile endpoints.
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

  @override
  Future<UserAccount> createUser({
    required String email,
    required String username,
    required String password,
    required String birthDate,
  }) async {
    final response = await _post(_root.replace(path: '/users'), {
      'email': email,
      'username': username,
      'password': password,
      'birth_date': birthDate,
    });
    return _userFromResponse(response);
  }

  @override
  Future<UserAccount> signIn({
    required String login,
    required String password,
  }) async {
    final response = await _post(_root.replace(path: '/auth/login'), {
      'login': login,
      'password': password,
    });
    return _userFromResponse(response);
  }

  @override
  Future<UserAccount> updateProfile({
    required String id,
    String? username,
    String? birthDate,
  }) async {
    final response = await _post(_root.replace(path: '/users/profile'), {
      'id': id,
      if (username != null && username.isNotEmpty) 'username': username,
      if (birthDate != null && birthDate.isNotEmpty) 'birth_date': birthDate,
    });
    return _userFromResponse(response);
  }

  Future<http.Response> _get(Uri uri) async {
    late final http.Response response;
    try {
      response = await _client.get(
        uri,
        headers: const {'Accept': 'application/json'},
      );
    } on Exception {
      throw AuthException('Could not reach the account service at $_baseUrl');
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return response;
    }

    throw AuthException(_errorMessage(response));
  }

  Future<http.Response> _post(Uri uri, Map<String, String> body) async {
    late final http.Response response;
    try {
      response = await _client.post(
        uri,
        headers: const {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
        body: jsonEncode(body),
      );
    } on Exception {
      throw AuthException('Could not reach the account service at $_baseUrl');
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return response;
    }

    throw AuthException(_errorMessage(response));
  }

  UserAccount _userFromResponse(http.Response response) {
    try {
      return UserAccount.fromJson(_decodeMap(response));
    } on FormatException catch (error) {
      throw AuthException(error.message);
    }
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
    throw const AuthException('Account service returned an unexpected response');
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
    return 'Account request failed (${response.statusCode})';
  }

  static String _normalizeBaseUrl(String value) {
    if (value.endsWith('/')) {
      return value.substring(0, value.length - 1);
    }
    return value;
  }
}
