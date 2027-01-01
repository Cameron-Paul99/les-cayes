import 'package:flutter/foundation.dart';

import 'package:les_cayes/auth/account_draft.dart';
import 'package:les_cayes/auth/auth_identity.dart';
import 'package:les_cayes/auth/user_account.dart';

/// In-memory signup and login state.
///
/// jacmel currently returns a verified Google or Apple identity only. Account
/// records are created locally until the backend can persist them.
class AuthSession extends ChangeNotifier {
  AuthIdentity? _pendingIdentity;
  UserAccount? _account;
  var _creatingProfile = false;

  AuthIdentity? get pendingIdentity => _pendingIdentity;

  UserAccount? get account => _account;

  bool get isSignedIn => _account != null;

  bool get needsProfile => _creatingProfile && _account == null;

  void beginProfile([AuthIdentity? identity]) {
    _creatingProfile = true;
    _pendingIdentity = identity;
    _account = null;
    notifyListeners();
  }

  void completeAccount(AccountDraft draft) {
    final identity = _pendingIdentity;
    _account = UserAccount(
      email: draft.email,
      username: draft.username,
      birthDate: draft.birthDate,
      provider: identity?.provider,
      providerSubject: identity?.subject,
      displayName: identity?.name,
    );
    _pendingIdentity = null;
    _creatingProfile = false;
    notifyListeners();
  }

  void cancelProfile() {
    if (!_creatingProfile && _pendingIdentity == null) {
      return;
    }
    _pendingIdentity = null;
    _creatingProfile = false;
    notifyListeners();
  }

  void signOut() {
    if (!_creatingProfile && _pendingIdentity == null && _account == null) {
      return;
    }
    _pendingIdentity = null;
    _account = null;
    _creatingProfile = false;
    notifyListeners();
  }
}
