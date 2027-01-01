import 'package:material_ui/material_ui.dart';

import 'package:les_cayes/auth/auth_identity.dart';
import 'package:les_cayes/auth/oauth_launcher_stub.dart'
    if (dart.library.io) 'package:les_cayes/auth/oauth_launcher_io.dart'
    if (dart.library.js_interop) 'package:les_cayes/auth/oauth_launcher_web.dart';

/// Completes a provider authorization URL and returns the verified identity.
abstract class OAuthLauncher {
  Future<AuthIdentity?> complete({
    required BuildContext context,
    required String provider,
    required Uri authorizationUrl,
  });
}

OAuthLauncher createOAuthLauncher() => createPlatformOAuthLauncher();
