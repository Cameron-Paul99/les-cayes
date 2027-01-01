import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:les_cayes/auth/auth_exception.dart';
import 'package:les_cayes/auth/oauth_launcher.dart';
import 'package:les_cayes/auth/user_account.dart';

OAuthLauncher createPlatformOAuthLauncher() => WebOAuthLauncher();

/// Opens the provider page in a browser tab.
///
/// jacmel callbacks currently return the saved user JSON on the backend origin, so
/// the web client cannot finish the session automatically after the redirect.
class WebOAuthLauncher implements OAuthLauncher {
  @override
  Future<UserAccount?> complete({
    required BuildContext context,
    required String provider,
    required Uri authorizationUrl,
  }) async {
    final launched = await launchUrl(
      authorizationUrl,
      mode: LaunchMode.externalApplication,
      webOnlyWindowName: '_blank',
    );
    if (!launched) {
      throw AuthException('Could not open $provider login');
    }
    throw AuthException(
      'Finish $provider login in the new tab. The jacmel callback returns the saved account as JSON.',
    );
  }
}
