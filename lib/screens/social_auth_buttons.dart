import 'package:material_ui/material_ui.dart';

import 'package:les_cayes/auth/auth_client.dart';
import 'package:les_cayes/auth/auth_exception.dart';
import 'package:les_cayes/auth/auth_identity.dart';
import 'package:les_cayes/auth/oauth_launcher.dart';
import 'package:les_cayes/auth/user_account.dart';

/// Google and Apple buttons backed by the jacmel login service.
class SocialAuthButtons extends StatefulWidget {
  const SocialAuthButtons({
    super.key,
    required this.api,
    required this.oauthLauncher,
    required this.onUser,
    this.googleLabel = 'Continue with Google',
    this.appleLabel = 'Continue with Apple',
  });

  final AuthClient api;
  final OAuthLauncher oauthLauncher;
  final ValueChanged<UserAccount> onUser;
  final String googleLabel;
  final String appleLabel;

  @override
  State<SocialAuthButtons> createState() => _SocialAuthButtonsState();
}

class _SocialAuthButtonsState extends State<SocialAuthButtons> {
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
      final user = await widget.oauthLauncher.complete(
        context: context,
        provider: provider,
        authorizationUrl: authorizationUrl,
      );
      if (!mounted || user == null) {
        return;
      }
      widget.onUser(user);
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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_loadingProviders)
          const Padding(
            padding: EdgeInsets.only(bottom: 16),
            child: Center(child: CircularProgressIndicator()),
          ),
        _SocialButton(
          label: widget.googleLabel,
          icon: Icons.login,
          busy: _busyProvider == 'google',
          enabled: _busyProvider == null && !_loadingProviders && googleEnabled,
          onPressed: () => _signIn('google'),
        ),
        const SizedBox(height: 12),
        _SocialButton(
          label: widget.appleLabel,
          icon: Icons.apple,
          busy: _busyProvider == 'apple',
          enabled: _busyProvider == null && !_loadingProviders && appleEnabled,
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
      ],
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

class _SocialButton extends StatelessWidget {
  const _SocialButton({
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
