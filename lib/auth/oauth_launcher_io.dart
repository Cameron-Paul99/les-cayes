import 'package:material_ui/material_ui.dart';

import 'package:les_cayes/auth/oauth_launcher.dart';
import 'package:les_cayes/auth/user_account.dart';
import 'package:les_cayes/screens/oauth_webview_page.dart';

OAuthLauncher createPlatformOAuthLauncher() => MobileOAuthLauncher();

class MobileOAuthLauncher implements OAuthLauncher {
  @override
  Future<UserAccount?> complete({
    required BuildContext context,
    required String provider,
    required Uri authorizationUrl,
  }) {
    return Navigator.of(context).push<UserAccount>(
      MaterialPageRoute(
        builder: (context) => OAuthWebViewPage(
          provider: provider,
          authorizationUrl: authorizationUrl,
        ),
      ),
    );
  }
}
