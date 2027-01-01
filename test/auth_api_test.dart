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

  test('createUser posts signup fields and reads the saved user', () async {
    final api = AuthApi(
      baseUrl: 'http://localhost:8080',
      client: MockClient((request) async {
        expect(request.method, 'POST');
        expect(request.url.path, '/users');
        expect(request.headers['Content-Type'], 'application/json');
        expect(jsonDecode(request.body), {
          'email': 'ada@example.com',
          'username': 'ada_lovelace',
          'password': 'correct-horse',
          'birth_date': '1815-12-10',
        });
        return http.Response(
          jsonEncode({
            'id': 'user-1',
            'email': 'ada@example.com',
            'username': 'ada_lovelace',
            'birth_date': '1815-12-10',
          }),
          201,
          headers: {'content-type': 'application/json'},
        );
      }),
    );

    final user = await api.createUser(
      email: 'ada@example.com',
      username: 'ada_lovelace',
      password: 'correct-horse',
      birthDate: '1815-12-10',
    );
    expect(user.id, 'user-1');
    expect(user.username, 'ada_lovelace');
    expect(user.needsProfile, isFalse);
  });

  test('signIn posts the login field and surfaces bad credentials', () async {
    final api = AuthApi(
      baseUrl: 'http://localhost:8080',
      client: MockClient((request) async {
        expect(request.url.path, '/auth/login');
        expect(jsonDecode(request.body), {
          'login': 'ada_lovelace',
          'password': 'wrong-password',
        });
        return http.Response(
          jsonEncode({'error': 'invalid login or password'}),
          401,
          headers: {'content-type': 'application/json'},
        );
      }),
    );

    expect(
      () => api.signIn(login: 'ada_lovelace', password: 'wrong-password'),
      throwsA(
        isA<AuthException>().having(
          (error) => error.message,
          'message',
          'invalid login or password',
        ),
      ),
    );
  });

  test('updateProfile posts the user id with username and birth date', () async {
    final api = AuthApi(
      baseUrl: 'http://localhost:8080',
      client: MockClient((request) async {
        expect(request.url.path, '/users/profile');
        expect(jsonDecode(request.body), {
          'id': 'user-2',
          'username': 'personexample',
          'birth_date': '2000-01-15',
        });
        return http.Response(
          jsonEncode({
            'id': 'user-2',
            'email': 'person@example.com',
            'username': 'personexample',
            'birth_date': '2000-01-15',
            'provider': 'google',
            'subject': 'google-user',
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      }),
    );

    final user = await api.updateProfile(
      id: 'user-2',
      username: 'personexample',
      birthDate: '2000-01-15',
    );
    expect(user.username, 'personexample');
    expect(user.needsProfile, isFalse);
  });

  test('parseUser reads the saved jacmel callback user', () {
    final user = OAuthCallback.parseUser(
      jsonEncode({
        'id': 'user-2',
        'provider': 'google',
        'subject': 'google-user',
        'email': 'person@example.com',
        'email_verified': true,
        'name': 'Person Example',
      }),
    );

    expect(user.id, 'user-2');
    expect(user.provider, 'google');
    expect(user.displayName, 'Person Example');
    expect(user.needsProfile, isTrue);
  });

  test('parseUser surfaces callback errors', () {
    expect(
      () => OAuthCallback.parseUser(jsonEncode({'error': 'invalid state'})),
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
