import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:les_cayes/app.dart';
import 'package:les_cayes/auth/account_draft.dart';
import 'package:les_cayes/auth/auth_client.dart';
import 'package:les_cayes/auth/auth_exception.dart';
import 'package:les_cayes/auth/auth_identity.dart';
import 'package:les_cayes/auth/auth_session.dart';
import 'package:les_cayes/auth/oauth_launcher.dart';
import 'package:les_cayes/auth/user_account.dart';

void main() {
  testWidgets('opens on the login page', (WidgetTester tester) async {
    await tester.pumpWidget(
      LesCayesApp(api: FakeAuthClient(), oauthLauncher: FakeOAuthLauncher()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Les Cayes'), findsOneWidget);
    expect(find.text('Username or email'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Log in'), findsOneWidget);
    expect(find.text('Continue with Google'), findsOneWidget);
    expect(find.text('Continue with Apple'), findsOneWidget);
    expect(find.text('Create an account'), findsOneWidget);
    expect(find.text('Your feed'), findsNothing);
  });

  testWidgets('creates an account with email', (WidgetTester tester) async {
    final session = AuthSession();
    addTearDown(session.dispose);

    await tester.pumpWidget(
      LesCayesApp(
        session: session,
        api: FakeAuthClient(),
        oauthLauncher: FakeOAuthLauncher(),
      ),
    );
    await tester.pumpAndSettle();

    await _openEmailSignup(tester);
    await _fillProfileForm(tester);
    await _submitProfile(tester);

    expect(find.text('Your feed'), findsOneWidget);
    expect(session.account?.email, 'new@example.com');
    expect(session.account?.username, 'newuser');
  });

  testWidgets('shows validation errors before creating an account', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      LesCayesApp(api: FakeAuthClient(), oauthLauncher: FakeOAuthLauncher()),
    );
    await tester.pumpAndSettle();

    await _openEmailSignup(tester);
    await _submitProfile(tester);

    expect(find.text('Enter an email address'), findsOneWidget);
    expect(find.text('Choose a username'), findsOneWidget);
    expect(find.text('Enter a password'), findsOneWidget);
    expect(find.text('Confirm your password'), findsOneWidget);
    expect(find.text('Enter your birth date'), findsOneWidget);
    expect(find.text('Your feed'), findsNothing);

    await _fillProfileForm(tester);
    await tester.pumpAndSettle();

    expect(find.text('Enter an email address'), findsNothing);
    expect(find.text('Choose a username'), findsNothing);
    expect(find.text('Enter a password'), findsNothing);
    expect(find.text('Confirm your password'), findsNothing);
    expect(find.text('Enter your birth date'), findsNothing);
  });

  testWidgets('logs in with username or email and password', (
    WidgetTester tester,
  ) async {
    final session = AuthSession();
    addTearDown(session.dispose);

    await tester.pumpWidget(
      LesCayesApp(
        session: session,
        api: FakeAuthClient(),
        oauthLauncher: FakeOAuthLauncher(),
      ),
    );
    await tester.pumpAndSettle();

    await _openEmailSignup(tester);
    await _fillProfileForm(tester);
    await _submitProfile(tester);
    expect(find.text('Your feed'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.person_outline));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('loginIdentifierField')),
      'newuser',
    );
    await tester.enterText(
      find.byKey(const Key('loginPasswordField')),
      'password1',
    );
    await tester.tap(find.byKey(const Key('loginButton')));
    await tester.pumpAndSettle();

    expect(find.text('Your feed'), findsOneWidget);
    expect(session.account?.username, 'newuser');

    await tester.tap(find.byIcon(Icons.person_outline));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('loginIdentifierField')),
      'new@example.com',
    );
    await tester.enterText(
      find.byKey(const Key('loginPasswordField')),
      'wrong-password',
    );
    await tester.tap(find.byKey(const Key('loginButton')));
    await tester.pumpAndSettle();

    expect(find.text('invalid login or password'), findsOneWidget);
    expect(find.text('Your feed'), findsNothing);
  });

  testWidgets('Google sign-in opens create profile with identity details', (
    WidgetTester tester,
  ) async {
    final session = AuthSession();
    addTearDown(session.dispose);
    final api = FakeAuthClient();

    await tester.pumpWidget(
      LesCayesApp(
        session: session,
        api: api,
        oauthLauncher: FakeOAuthLauncher(
          api: api,
          user: const UserAccount(
            id: 'google-1',
            email: 'person@example.com',
            username: '',
            birthDate: null,
            provider: 'google',
            providerSubject: 'google-user',
            displayName: 'Person Example',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Continue with Google'));
    await tester.pumpAndSettle();

    expect(find.text('Choose a username and birth date'), findsOneWidget);
    expect(find.text('Connected with google'), findsOneWidget);
    expect(find.textContaining('person@example.com'), findsOneWidget);
    expect(find.text('personexample'), findsOneWidget);
    expect(find.byKey(const Key('emailField')), findsNothing);
    expect(find.byKey(const Key('passwordField')), findsNothing);
    expect(find.byKey(const Key('confirmPasswordField')), findsNothing);
    expect(find.text('Your feed'), findsNothing);
    expect(session.pendingUser?.email, 'person@example.com');

    await tester.tap(find.byKey(const Key('finishAccountButton')));
    await tester.pumpAndSettle();
    expect(find.text('Choose a username'), findsNothing);
    expect(find.text('Enter your birth date'), findsOneWidget);

    await _fillSocialProfileForm(tester, username: 'personexample');
    await _submitSocialProfile(tester);

    expect(find.text('Your feed'), findsOneWidget);
    expect(session.account?.provider, 'google');
    expect(session.account?.email, 'person@example.com');
    expect(session.account?.username, 'personexample');
  });

  testWidgets('create account with Google opens the profile form', (
    WidgetTester tester,
  ) async {
    final session = AuthSession();
    addTearDown(session.dispose);
    final api = FakeAuthClient();

    await tester.pumpWidget(
      LesCayesApp(
        session: session,
        api: api,
        oauthLauncher: FakeOAuthLauncher(
          api: api,
          user: const UserAccount(
            id: 'google-1',
            email: 'person@example.com',
            username: '',
            birthDate: null,
            provider: 'google',
            providerSubject: 'google-user',
            displayName: 'Person Example',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Create an account'));
    await tester.tap(find.text('Create an account'));
    await tester.pumpAndSettle();

    expect(find.text('Create account with Google'), findsOneWidget);
    expect(find.text('Create account with Apple'), findsOneWidget);
    expect(find.text('Create account with email'), findsOneWidget);

    await tester.tap(find.text('Create account with Google'));
    await tester.pumpAndSettle();

    expect(find.text('Choose a username and birth date'), findsOneWidget);
    expect(find.text('Connected with google'), findsOneWidget);
    expect(find.byKey(const Key('usernameField')), findsOneWidget);
    expect(find.byKey(const Key('birthDateField')), findsOneWidget);
    expect(find.byKey(const Key('emailField')), findsNothing);
    expect(find.byKey(const Key('passwordField')), findsNothing);
    expect(session.pendingUser?.email, 'person@example.com');

    await _fillSocialProfileForm(tester, username: 'personexample');
    await _submitSocialProfile(tester);

    expect(find.text('Your feed'), findsOneWidget);
    expect(session.account?.username, 'personexample');
    expect(session.account?.provider, 'google');

    await tester.tap(find.byIcon(Icons.person_outline));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Continue with Google'));
    await tester.pumpAndSettle();

    expect(find.text('Your feed'), findsOneWidget);
    expect(find.text('Choose a username and birth date'), findsNothing);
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
        UserAccount(
          id: 'apple-1',
          email: 'apple@example.com',
          username: 'ada',
          birthDate: DateTime(1990, 12, 10),
          provider: 'apple',
          providerSubject: 'apple-user',
          displayName: 'Ada Lovelace',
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

    expect(find.text('ada'), findsOneWidget);
    expect(find.text('apple@example.com'), findsOneWidget);
    expect(find.text('Born 1990-12-10'), findsOneWidget);
    expect(find.text('Connected with apple'), findsOneWidget);

    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();

    expect(find.text('Continue with Google'), findsOneWidget);
    expect(find.text('Log in'), findsOneWidget);
  });
}

Future<void> _openEmailSignup(WidgetTester tester) async {
  await tester.ensureVisible(find.text('Create an account'));
  await tester.tap(find.text('Create an account'));
  await tester.pumpAndSettle();
  expect(find.text('Create your Les Cayes account'), findsOneWidget);
  await tester.tap(find.byKey(const Key('createWithEmailButton')));
  await tester.pumpAndSettle();
  expect(find.text('Create your Les Cayes profile'), findsOneWidget);
}

Future<void> _fillProfileForm(
  WidgetTester tester, {
  String email = 'new@example.com',
  String username = 'newuser',
}) async {
  final emailField = tester.widget<TextField>(
    find.byKey(const Key('emailField')),
  );
  if (emailField.enabled ?? true) {
    await tester.enterText(find.byKey(const Key('emailField')), email);
  }
  await tester.enterText(find.byKey(const Key('usernameField')), username);
  await tester.enterText(find.byKey(const Key('passwordField')), 'password1');
  await tester.enterText(
    find.byKey(const Key('confirmPasswordField')),
    'password1',
  );
  await tester.enterText(find.byKey(const Key('birthDateField')), '2000-01-15');
}

Future<void> _fillSocialProfileForm(
  WidgetTester tester, {
  required String username,
}) async {
  await tester.enterText(find.byKey(const Key('usernameField')), username);
  await tester.enterText(find.byKey(const Key('birthDateField')), '2000-01-15');
}

Future<void> _submitProfile(WidgetTester tester) async {
  await tester.ensureVisible(find.byKey(const Key('createAccountButton')));
  await tester.tap(find.byKey(const Key('createAccountButton')));
  await tester.pumpAndSettle();
}

Future<void> _submitSocialProfile(WidgetTester tester) async {
  await tester.ensureVisible(find.byKey(const Key('finishAccountButton')));
  await tester.tap(find.byKey(const Key('finishAccountButton')));
  await tester.pumpAndSettle();
}

class FakeAuthClient implements AuthClient {
  FakeAuthClient({
    this.providers = const AuthProviders(google: true, apple: true),
    this.startError,
  });

  final AuthProviders providers;
  final String? startError;
  final Map<String, UserAccount> _users = {};
  final Map<String, String> _passwords = {};
  var _nextId = 1;

  @override
  Future<AuthProviders> fetchProviders() async => providers;

  @override
  Future<Uri> startLogin(String provider) async {
    if (startError != null) {
      throw AuthException(startError!);
    }
    return Uri.parse('https://example.com/$provider');
  }

  @override
  Future<UserAccount> createUser({
    required String email,
    required String username,
    required String password,
    required String birthDate,
  }) async {
    final duplicate = _users.values.any(
      (user) =>
          user.email.toLowerCase() == email.toLowerCase() ||
          user.username.toLowerCase() == username.toLowerCase(),
    );
    if (duplicate) {
      throw const AuthException('email or username already exists');
    }
    final user = UserAccount(
      id: 'user-${_nextId++}',
      email: email.toLowerCase(),
      username: username,
      birthDate: AccountValidator.parseBirthDate(birthDate),
    );
    _users[user.id] = user;
    _passwords[user.id] = password;
    return user;
  }

  @override
  Future<UserAccount> signIn({
    required String login,
    required String password,
  }) async {
    final value = login.trim().toLowerCase();
    for (final user in _users.values) {
      final matches =
          user.email.toLowerCase() == value ||
          user.username.toLowerCase() == value;
      if (matches && _passwords[user.id] == password) {
        return user;
      }
    }
    throw const AuthException('invalid login or password');
  }

  @override
  Future<UserAccount> updateProfile({
    required String id,
    String? username,
    String? birthDate,
  }) async {
    final current = _users[id];
    if (current == null) {
      throw const AuthException('user not found');
    }
    if (username != null) {
      final taken = _users.values.any(
        (user) =>
            user.id != id &&
            user.username.toLowerCase() == username.toLowerCase(),
      );
      if (taken) {
        throw const AuthException('email or username already exists');
      }
    }
    final updated = UserAccount(
      id: current.id,
      email: current.email,
      username: username ?? current.username,
      birthDate: birthDate == null
          ? current.birthDate
          : AccountValidator.parseBirthDate(birthDate),
      provider: current.provider,
      providerSubject: current.providerSubject,
      displayName: current.displayName,
    );
    _users[id] = updated;
    return updated;
  }

  UserAccount saveSocialUser(UserAccount user) {
    final existing = _users[user.id];
    if (existing != null) {
      return existing;
    }
    _users[user.id] = user;
    return user;
  }
}

class FakeOAuthLauncher implements OAuthLauncher {
  FakeOAuthLauncher({this.api, this.user});

  final FakeAuthClient? api;
  final UserAccount? user;

  @override
  Future<UserAccount?> complete({
    required BuildContext context,
    required String provider,
    required Uri authorizationUrl,
  }) async {
    final account = user;
    if (account == null) {
      return null;
    }
    return api?.saveSocialUser(account) ?? account;
  }
}
