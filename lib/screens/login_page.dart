import 'package:material_ui/material_ui.dart';

import 'package:les_cayes/auth/auth_client.dart';
import 'package:les_cayes/auth/auth_exception.dart';
import 'package:les_cayes/auth/auth_identity.dart';
import 'package:les_cayes/auth/auth_session.dart';
import 'package:les_cayes/auth/oauth_launcher.dart';

/// Google and Apple sign-in screen backed by the jacmel login service.
class LoginPage extends StatefulWidget {
  const LoginPage({
    super.key,
    required this.session,
    required this.api,
    required this.oauthLauncher,
  });

  final AuthSession session;
  final AuthClient api;
  final OAuthLauncher oauthLauncher;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  AuthProviders? _providers;
  String? _error;
  String? _busyProvider;
  var _loadingProviders = true;

  @override
  void initState() {
    super.initState();
    _loadProviders();
  }

  Future<void> _loadProviders() async {
    setState(() {
      _loadingProviders = true;
      _error = null;
    });

    try {
      final providers = await widget.api.fetchProviders();
      if (!mounted) {
        return;
      }
      setState(() {
        _providers = providers;
        _loadingProviders = false;
      });
    } on AuthException catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _loadingProviders = false;
        _error = error.message;
        _providers = const AuthProviders(google: true, apple: true);
      });
    }
  }

  Future<void> _signIn(String provider) async {
    setState(() {
      _busyProvider = provider;
      _error = null;
    });

    try {
      final authorizationUrl = await widget.api.startLogin(provider);
      if (!mounted) {
        return;
      }
      final identity = await widget.oauthLauncher.complete(
        context: context,
        provider: provider,
        authorizationUrl: authorizationUrl,
      );
      if (!mounted || identity == null) {
        return;
      }
      widget.session.beginProfile(identity);
    } on AuthException catch (error) {
      if (!mounted) {
        return;
      }
      setState(() => _error = error.message);
    } finally {
      if (mounted) {
        setState(() => _busyProvider = null);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final providers = _providers;
    final googleEnabled = providers?.google ?? true;
    final appleEnabled = providers?.apple ?? true;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Spacer(),
                  Icon(
                    Icons.forum_outlined,
                    size: 56,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Les Cayes',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Sign in or create an account to continue to your feed, messages, and profile.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const Spacer(),
                  if (_loadingProviders)
                    const Padding(
                      padding: EdgeInsets.only(bottom: 16),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                  _LoginButton(
                    label: 'Continue with Google',
                    icon: Icons.login,
                    busy: _busyProvider == 'google',
                    enabled:
                        _busyProvider == null &&
                        !_loadingProviders &&
                        googleEnabled,
                    onPressed: () => _signIn('google'),
                  ),
                  const SizedBox(height: 12),
                  _LoginButton(
                    label: 'Continue with Apple',
                    icon: Icons.apple,
                    busy: _busyProvider == 'apple',
                    enabled:
                        _busyProvider == null &&
                        !_loadingProviders &&
                        appleEnabled,
                    filled: true,
                    onPressed: () => _signIn('apple'),
                  ),
                  if (!googleEnabled || !appleEnabled) ...[
                    const SizedBox(height: 12),
                    Text(
                      _unavailableMessage(googleEnabled, appleEnabled),
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                  if (_error != null) ...[
                    const SizedBox(height: 16),
                    Text(
                      _error!,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.error,
                      ),
                    ),
                    TextButton(
                      onPressed: _busyProvider == null ? _loadProviders : null,
                      child: const Text('Try again'),
                    ),
                  ],
                  const SizedBox(height: 16),
                  TextButton(
                    onPressed: _busyProvider == null
                        ? () => widget.session.beginProfile()
                        : null,
                    child: const Text('Create an account'),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _unavailableMessage(bool googleEnabled, bool appleEnabled) {
    if (!googleEnabled && !appleEnabled) {
      return 'Google and Apple login are not configured on the server.';
    }
    if (!googleEnabled) {
      return 'Google login is not configured on the server.';
    }
    return 'Apple login is not configured on the server.';
  }
}

class _LoginButton extends StatelessWidget {
  const _LoginButton({
    required this.label,
    required this.icon,
    required this.busy,
    required this.enabled,
    required this.onPressed,
    this.filled = false,
  });

  final String label;
  final IconData icon;
  final bool busy;
  final bool enabled;
  final VoidCallback onPressed;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final onTap = enabled && !busy ? onPressed : null;
    final buttonIcon = busy
        ? const SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        : Icon(icon);

    if (filled) {
      return FilledButton.icon(
        onPressed: onTap,
        icon: buttonIcon,
        label: Text(label),
      );
    }

    return OutlinedButton.icon(
      onPressed: onTap,
      icon: buttonIcon,
      label: Text(label),
    );
  }
}
