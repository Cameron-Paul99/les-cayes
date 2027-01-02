import 'package:flutter/foundation.dart';

import 'package:les_cayes/auth/user_account.dart';

/// Signed-in account state for the current app run.
///
/// jacmel returns the user record and does not issue a session token yet, so the
/// app keeps the returned account in memory until sign-out or reload.
class AuthSession extends ChangeNotifier {
  UserAccount? _pendingUser;
  UserAccount? _account;
  var _choosingSignup = false;
  var _creatingProfile = false;

  UserAccount? get pendingUser => _pendingUser;

  UserAccount? get account => _account;

  bool get isSignedIn => _account != null;

  bool get isChoosingSignup =>
      _choosingSignup && !_creatingProfile && _account == null;

  bool get needsProfile => _creatingProfile && _account == null;

  void beginSignup() {
    _choosingSignup = true;
    _creatingProfile = false;
    _pendingUser = null;
    _account = null;
    notifyListeners();
  }

  void beginProfile() {
    _choosingSignup = true;
    _creatingProfile = true;
    _pendingUser = null;
    _account = null;
    notifyListeners();
  }

  /// Stores a jacmel user. Incomplete Google or Apple accounts continue on the
  /// username and birth date page.
  void signIn(UserAccount user) {
    if (user.needsProfile) {
      _pendingUser = user;
      _choosingSignup = true;
      _creatingProfile = true;
      _account = null;
      notifyListeners();
      return;
    }

    _account = user;
    _pendingUser = null;
    _choosingSignup = false;
    _creatingProfile = false;
    notifyListeners();
  }

  void cancelSignup() {
    if (!_choosingSignup && !_creatingProfile && _pendingUser == null) {
      return;
    }
    _pendingUser = null;
    _choosingSignup = false;
    _creatingProfile = false;
    notifyListeners();
  }

  void cancelProfile() {
    if (_pendingUser != null) {
      cancelSignup();
      return;
    }
    if (!_creatingProfile) {
      return;
    }
    _creatingProfile = false;
    _choosingSignup = true;
    notifyListeners();
  }

  void signOut() {
    if (!_choosingSignup &&
        !_creatingProfile &&
        _pendingUser == null &&
        _account == null) {
      return;
    }
    _pendingUser = null;
    _account = null;
    _choosingSignup = false;
    _creatingProfile = false;
    notifyListeners();
  }
}
