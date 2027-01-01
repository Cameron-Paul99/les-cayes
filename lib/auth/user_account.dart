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
