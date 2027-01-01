import 'package:flutter/foundation.dart';

import 'package:les_cayes/auth/auth_identity.dart';

/// In-memory login state. jacmel currently returns a verified identity only.
class AuthSession extends ChangeNotifier {
  AuthIdentity? _identity;

  AuthIdentity? get identity => _identity;

  bool get isSignedIn => _identity != null;

  void signIn(AuthIdentity identity) {
    _identity = identity;
    notifyListeners();
  }

  void signOut() {
    if (_identity == null) {
      return;
    }
    _identity = null;
    notifyListeners();
  }
}
