import 'package:material_ui/material_ui.dart';

import 'package:les_cayes/auth/auth_api.dart';
import 'package:les_cayes/auth/auth_client.dart';
import 'package:les_cayes/auth/auth_session.dart';
import 'package:les_cayes/auth/oauth_launcher.dart';
import 'package:les_cayes/screens/auth_gate.dart';
import 'package:les_cayes/theme/app_theme.dart';

class LesCayesApp extends StatefulWidget {
  const LesCayesApp({super.key, this.session, this.api, this.oauthLauncher});

  final AuthSession? session;
  final AuthClient? api;
  final OAuthLauncher? oauthLauncher;

  @override
  State<LesCayesApp> createState() => _LesCayesAppState();
}

class _LesCayesAppState extends State<LesCayesApp> {
  late final AuthSession _session = widget.session ?? AuthSession();
  late final bool _ownsSession = widget.session == null;
  late final AuthClient _api = widget.api ?? AuthApi();
  late final OAuthLauncher _oauthLauncher =
      widget.oauthLauncher ?? createOAuthLauncher();

  @override
  void dispose() {
    if (_ownsSession) {
      _session.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Les Cayes',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      home: AuthGate(
        session: _session,
        api: _api,
        oauthLauncher: _oauthLauncher,
      ),
    );
  }
}
