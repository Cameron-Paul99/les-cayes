import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:les_cayes/auth/auth_api.dart';
import 'package:les_cayes/auth/auth_exception.dart';
import 'package:les_cayes/auth/oauth_callback.dart';

void main() {
  test('fetchProviders reads jacmel provider flags', () async {
    final api = AuthApi(
      baseUrl: 'http://localhost:8080',
      client: MockClient((request) async {
        expect(request.url.path, '/auth/providers');
        expect(request.headers['Accept'], 'application/json');
        return http.Response(
          jsonEncode({'google': true, 'apple': false}),
          200,
          headers: {'content-type': 'application/json'},
        );
      }),
    );

    final providers = await api.fetchProviders();
    expect(providers.google, isTrue);
    expect(providers.apple, isFalse);
  });

  test('startLogin requests the JSON authorization URL', () async {
    final api = AuthApi(
      baseUrl: 'http://localhost:8080',
      client: MockClient((request) async {
        expect(request.url.path, '/auth/google/login');
        expect(request.url.queryParameters['format'], 'json');
        return http.Response(
          jsonEncode({
            'authorization_url':
                'https://accounts.google.com/o/oauth2/v2/auth?client_id=abc',
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      }),
    );

    final url = await api.startLogin('google');
    expect(url.host, 'accounts.google.com');
  });

  test('startLogin surfaces backend configuration errors', () async {
    final api = AuthApi(
      baseUrl: 'http://localhost:8080',
      client: MockClient((request) async {
        return http.Response(
          jsonEncode({'error': 'apple login is not configured'}),
          503,
          headers: {'content-type': 'application/json'},
        );
      }),
    );

    expect(
      () => api.startLogin('apple'),
      throwsA(
        isA<AuthException>().having(
          (error) => error.message,
          'message',
          'apple login is not configured',
        ),
      ),
    );
  });

  test('parseIdentity reads the jacmel callback payload', () {
    final identity = OAuthCallback.parseIdentity(
      jsonEncode({
        'provider': 'google',
        'subject': 'google-user',
        'email': 'person@example.com',
        'email_verified': true,
        'name': 'Person Example',
      }),
    );

    expect(identity.provider, 'google');
    expect(identity.displayName, 'Person Example');
    expect(identity.emailVerified, isTrue);
  });

  test('parseIdentity surfaces callback errors', () {
    expect(
      () => OAuthCallback.parseIdentity(jsonEncode({'error': 'invalid state'})),
      throwsA(
        isA<AuthException>().having(
          (error) => error.message,
          'message',
          'invalid state',
        ),
      ),
    );
  });
}
