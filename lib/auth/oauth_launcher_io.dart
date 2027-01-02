import 'package:material_ui/material_ui.dart';

import 'package:les_cayes/auth/auth_identity.dart';
import 'package:les_cayes/auth/oauth_launcher.dart';
import 'package:les_cayes/screens/oauth_webview_page.dart';

OAuthLauncher createPlatformOAuthLauncher() => MobileOAuthLauncher();

class MobileOAuthLauncher implements OAuthLauncher {
  @override
  Future<AuthIdentity?> complete({
    required BuildContext context,
    required String provider,
    required Uri authorizationUrl,
  }) {
    return Navigator.of(context).push<AuthIdentity>(
      MaterialPageRoute(
        builder: (context) => OAuthWebViewPage(
          provider: provider,
          authorizationUrl: authorizationUrl,
        ),
      ),
    );
  }
}
