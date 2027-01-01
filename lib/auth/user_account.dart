/// Local account created from the profile form.
///
/// jacmel does not persist accounts yet, so this stays in memory for the session.
class UserAccount {
  const UserAccount({
    required this.email,
    required this.username,
    required this.birthDate,
    this.provider,
    this.providerSubject,
    this.displayName,
  });

  final String email;
  final String username;
  final DateTime birthDate;
  final String? provider;
  final String? providerSubject;
  final String? displayName;
}

/// Account plus the password collected at signup.
///
/// Password login is checked in memory until jacmel can persist accounts.
class StoredAccount {
  const StoredAccount({required this.account, required this.password});

  final UserAccount account;
  final String password;
}
