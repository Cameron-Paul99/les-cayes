import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:les_cayes/app.dart';
import 'package:les_cayes/auth/auth_client.dart';
import 'package:les_cayes/auth/auth_exception.dart';
import 'package:les_cayes/auth/auth_identity.dart';
import 'package:les_cayes/auth/auth_session.dart';
import 'package:les_cayes/auth/oauth_launcher.dart';

void main() {
  testWidgets('opens on the login page', (WidgetTester tester) async {
    await tester.pumpWidget(
      LesCayesApp(api: FakeAuthClient(), oauthLauncher: FakeOAuthLauncher()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Les Cayes'), findsOneWidget);
    expect(find.text('Continue with Google'), findsOneWidget);
    expect(find.text('Continue with Apple'), findsOneWidget);
    expect(find.text('Your feed'), findsNothing);
  });

  testWidgets('signs in with Google and opens the feed', (
    WidgetTester tester,
  ) async {
    final session = AuthSession();
    addTearDown(session.dispose);

    await tester.pumpWidget(
      LesCayesApp(
        session: session,
        api: FakeAuthClient(),
        oauthLauncher: FakeOAuthLauncher(
          identity: const AuthIdentity(
            provider: 'google',
            subject: 'google-user',
            email: 'person@example.com',
            name: 'Person Example',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Continue with Google'));
    await tester.pumpAndSettle();

    expect(find.text('Your feed'), findsOneWidget);
    expect(session.identity?.email, 'person@example.com');
  });

  testWidgets('shows a login error from the backend', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      LesCayesApp(
        api: FakeAuthClient(startError: 'google login is not configured'),
        oauthLauncher: FakeOAuthLauncher(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Continue with Google'));
    await tester.pumpAndSettle();

    expect(find.text('google login is not configured'), findsOneWidget);
    expect(find.text('Your feed'), findsNothing);
  });

  testWidgets('switches tabs and can sign out', (WidgetTester tester) async {
    final session = AuthSession()
      ..signIn(
        const AuthIdentity(
          provider: 'apple',
          subject: 'apple-user',
          email: 'apple@example.com',
          name: 'Ada Lovelace',
        ),
      );
    addTearDown(session.dispose);

    await tester.pumpWidget(
      LesCayesApp(
        session: session,
        api: FakeAuthClient(),
        oauthLauncher: FakeOAuthLauncher(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Your feed'), findsOneWidget);

    await tester.tap(find.text('Discover'));
    await tester.pumpAndSettle();

    expect(
      find.text('Search, trends, and suggested profiles will live here.'),
      findsOneWidget,
    );

    await tester.tap(find.byIcon(Icons.person_outline));
    await tester.pumpAndSettle();

    expect(find.text('Ada Lovelace'), findsOneWidget);
    expect(find.text('Signed in with apple'), findsOneWidget);

    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();

    expect(find.text('Continue with Google'), findsOneWidget);
  });
}

class FakeAuthClient implements AuthClient {
  FakeAuthClient({
    this.providers = const AuthProviders(google: true, apple: true),
    this.startError,
  });

  final AuthProviders providers;
  final String? startError;

  @override
  Future<AuthProviders> fetchProviders() async => providers;

  @override
  Future<Uri> startLogin(String provider) async {
    if (startError != null) {
      throw AuthException(startError!);
    }
    return Uri.parse('https://example.com/$provider');
  }
}

class FakeOAuthLauncher implements OAuthLauncher {
  FakeOAuthLauncher({this.identity});

  final AuthIdentity? identity;

  @override
  Future<AuthIdentity?> complete({
    required BuildContext context,
    required String provider,
    required Uri authorizationUrl,
  }) async {
    return identity;
  }
}
