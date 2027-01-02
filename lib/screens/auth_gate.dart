import 'package:material_ui/material_ui.dart';

import 'package:les_cayes/auth/auth_client.dart';
import 'package:les_cayes/auth/auth_session.dart';
import 'package:les_cayes/auth/oauth_launcher.dart';
import 'package:les_cayes/screens/app_shell.dart';
import 'package:les_cayes/screens/login_page.dart';

/// Shows the login page until jacmel returns a verified identity.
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
        final identity = session.identity;
        if (identity == null) {
          return LoginPage(
            session: session,
            api: api,
            oauthLauncher: oauthLauncher,
          );
        }
        return AppShell(identity: identity, onSignOut: session.signOut);
      },
    );
  }
}
