/// Account record returned by jacmel.
class UserAccount {
  const UserAccount({
    required this.id,
    required this.email,
    required this.username,
    required this.birthDate,
    this.provider,
    this.providerSubject,
    this.displayName,
  });

  final String id;
  final String email;
  final String username;
  final DateTime? birthDate;
  final String? provider;
  final String? providerSubject;
  final String? displayName;

  /// Google and Apple accounts stay unset until username and birth date are saved.
  bool get needsProfile => username.trim().isEmpty || birthDate == null;

  factory UserAccount.fromJson(Map<String, dynamic> json) {
    final id = json['id'] as String? ?? '';
    if (id.isEmpty) {
      throw const FormatException('Account response is missing an id');
    }

    final birthDate = json['birth_date'] as String?;
    return UserAccount(
      id: id,
      email: json['email'] as String? ?? '',
      username: json['username'] as String? ?? '',
      birthDate: birthDate == null || birthDate.isEmpty
          ? null
          : DateTime.tryParse(birthDate),
      provider: json['provider'] as String?,
      providerSubject: json['subject'] as String?,
      displayName: json['name'] as String?,
    );
  }
}
