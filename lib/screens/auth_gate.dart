import 'package:material_ui/material_ui.dart';

import 'package:les_cayes/auth/auth_client.dart';
import 'package:les_cayes/auth/auth_session.dart';
import 'package:les_cayes/auth/oauth_launcher.dart';
import 'package:les_cayes/screens/app_shell.dart';
import 'package:les_cayes/screens/complete_social_profile_page.dart';
import 'package:les_cayes/screens/create_account_page.dart';
import 'package:les_cayes/screens/create_profile_page.dart';
import 'package:les_cayes/screens/login_page.dart';

/// Routes between login, signup, profile creation, and the signed-in app.
class AuthGate extends StatelessWidget {
  const AuthGate({
    super.key,
    required this.session,
    required this.api,
    required this.oauthLauncher,
  });

  final AuthSession session;
  final AuthClient api;
  final OAuthLauncher oauthLauncher;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: session,
      builder: (context, _) {
        final account = session.account;
        if (account != null) {
          return AppShell(account: account, onSignOut: session.signOut);
        }
        if (session.needsProfile) {
          final pendingUser = session.pendingUser;
          if (pendingUser != null) {
            return CompleteSocialProfilePage(
              session: session,
              api: api,
              user: pendingUser,
            );
          }
          return CreateProfilePage(session: session, api: api);
        }
        if (session.isChoosingSignup) {
          return CreateAccountPage(
            session: session,
            api: api,
            oauthLauncher: oauthLauncher,
          );
        }
        return LoginPage(
          session: session,
          api: api,
          oauthLauncher: oauthLauncher,
        );
      },
    );
  }
}
