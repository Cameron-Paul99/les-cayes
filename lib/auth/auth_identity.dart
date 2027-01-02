/// Verified Google or Apple identity returned by the jacmel callback.
class AuthIdentity {
  const AuthIdentity({
    required this.provider,
    required this.subject,
    this.email,
    this.emailVerified = false,
    this.name,
  });

  final String provider;
  final String subject;
  final String? email;
  final bool emailVerified;
  final String? name;

  String get displayName {
    final trimmedName = name?.trim();
    if (trimmedName != null && trimmedName.isNotEmpty) {
      return trimmedName;
    }
    final trimmedEmail = email?.trim();
    if (trimmedEmail != null && trimmedEmail.isNotEmpty) {
      return trimmedEmail;
    }
    return subject;
  }

  factory AuthIdentity.fromJson(Map<String, dynamic> json) {
    final provider = json['provider'] as String? ?? '';
    final subject = json['subject'] as String? ?? '';
    if (provider.isEmpty || subject.isEmpty) {
      throw const FormatException(
        'Login response is missing provider identity',
      );
    }

    return AuthIdentity(
      provider: provider,
      subject: subject,
      email: json['email'] as String?,
      emailVerified: json['email_verified'] == true,
      name: json['name'] as String?,
    );
  }
}

/// Which login providers the jacmel backend has configured.
class AuthProviders {
  const AuthProviders({required this.google, required this.apple});

  final bool google;
  final bool apple;

  factory AuthProviders.fromJson(Map<String, dynamic> json) {
    return AuthProviders(
      google: json['google'] == true,
      apple: json['apple'] == true,
    );
  }
}
