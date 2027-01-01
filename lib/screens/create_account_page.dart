import 'package:material_ui/material_ui.dart';

import 'package:les_cayes/auth/auth_client.dart';
import 'package:les_cayes/auth/auth_session.dart';
import 'package:les_cayes/auth/oauth_launcher.dart';
import 'package:les_cayes/screens/social_auth_buttons.dart';

/// Lets a new user start signup with Google, Apple, or email.
class CreateAccountPage extends StatelessWidget {
  const CreateAccountPage({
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
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Create account'),
        leading: IconButton(
          tooltip: 'Back',
          icon: const Icon(Icons.arrow_back),
          onPressed: session.cancelSignup,
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Create your Les Cayes account',
                    style: theme.textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Continue with Google or Apple, or create an account with email.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 24),
                  SocialAuthButtons(
                    api: api,
                    oauthLauncher: oauthLauncher,
                    googleLabel: 'Create account with Google',
                    appleLabel: 'Create account with Apple',
                    onIdentity: session.continueWithIdentity,
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      const Expanded(child: Divider()),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Text(
                          'or',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                      const Expanded(child: Divider()),
                    ],
                  ),
                  const SizedBox(height: 24),
                  OutlinedButton(
                    key: const Key('createWithEmailButton'),
                    onPressed: () => session.beginProfile(),
                    child: const Text('Create account with email'),
                  ),
                  const SizedBox(height: 16),
                  TextButton(
                    onPressed: session.cancelSignup,
                    child: const Text('Already have an account? Log in'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
