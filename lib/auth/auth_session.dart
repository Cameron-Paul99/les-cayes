import 'package:flutter/foundation.dart';

import 'package:les_cayes/auth/account_draft.dart';
import 'package:les_cayes/auth/auth_identity.dart';
import 'package:les_cayes/auth/user_account.dart';

/// In-memory signup and login state.
///
/// jacmel currently returns a verified Google or Apple identity only. Account
/// records are created locally until the backend can persist them.
class AuthSession extends ChangeNotifier {
  final List<StoredAccount> _accounts = [];
  AuthIdentity? _pendingIdentity;
  UserAccount? _account;
  var _choosingSignup = false;
  var _creatingProfile = false;

  AuthIdentity? get pendingIdentity => _pendingIdentity;

  UserAccount? get account => _account;

  bool get isSignedIn => _account != null;

  bool get isChoosingSignup =>
      _choosingSignup && !_creatingProfile && _account == null;

  bool get needsProfile => _creatingProfile && _account == null;

  void beginSignup() {
    _choosingSignup = true;
    _creatingProfile = false;
    _pendingIdentity = null;
    _account = null;
    notifyListeners();
  }

  void beginProfile([AuthIdentity? identity]) {
    _choosingSignup = true;
    _creatingProfile = true;
    _pendingIdentity = identity;
    _account = null;
    notifyListeners();
  }

  String? completeAccount(AccountDraft draft) {
    final identity = _pendingIdentity;
    final email = draft.email.toLowerCase();
    final username = draft.username.toLowerCase();
    final duplicate = _accounts.any(
      (stored) =>
          stored.account.email.toLowerCase() == email ||
          stored.account.username.toLowerCase() == username,
    );
    if (duplicate) {
      return 'An account with that email or username already exists';
    }

    final account = UserAccount(
      email: draft.email,
      username: draft.username,
      birthDate: draft.birthDate,
      provider: identity?.provider,
      providerSubject: identity?.subject,
      displayName: identity?.name,
    );
    _accounts.add(StoredAccount(account: account, password: draft.password));
    _account = account;
    _pendingIdentity = null;
    _choosingSignup = false;
    _creatingProfile = false;
    notifyListeners();
    return null;
  }

  String? signInWithPassword({
    required String identifier,
    required String password,
  }) {
    final value = identifier.trim().toLowerCase();
    if (value.isEmpty) {
      return 'Enter a username or email';
    }
    if (password.isEmpty) {
      return 'Enter a password';
    }

    for (final stored in _accounts) {
      final account = stored.account;
      final matchesIdentifier =
          account.email.toLowerCase() == value ||
          account.username.toLowerCase() == value;
      if (matchesIdentifier &&
          stored.password.isNotEmpty &&
          stored.password == password) {
        _account = account;
        _pendingIdentity = null;
        _choosingSignup = false;
        _creatingProfile = false;
        notifyListeners();
        return null;
      }
    }
    return 'Incorrect username, email, or password';
  }

  void continueWithIdentity(AuthIdentity identity) {
    for (final stored in _accounts) {
      final account = stored.account;
      final sameProvider =
          account.provider == identity.provider &&
          account.providerSubject == identity.subject;
      final sameEmail =
          identity.email != null &&
          identity.email!.trim().isNotEmpty &&
          account.email.toLowerCase() == identity.email!.trim().toLowerCase();
      if (sameProvider || sameEmail) {
        _account = account;
        _pendingIdentity = null;
        _choosingSignup = false;
        _creatingProfile = false;
        notifyListeners();
        return;
      }
    }
    beginProfile(identity);
  }

  void cancelSignup() {
    if (!_choosingSignup && !_creatingProfile && _pendingIdentity == null) {
      return;
    }
    _pendingIdentity = null;
    _choosingSignup = false;
    _creatingProfile = false;
    notifyListeners();
  }

  void cancelProfile() {
    if (_pendingIdentity != null) {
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
        _pendingIdentity == null &&
        _account == null) {
      return;
    }
    _pendingIdentity = null;
    _account = null;
    _choosingSignup = false;
    _creatingProfile = false;
    notifyListeners();
  }
}
