/// Validated values from the create-profile form.
class AccountDraft {
  const AccountDraft({
    required this.email,
    required this.username,
    required this.password,
    required this.birthDate,
  });

  final String email;
  final String username;
  final String password;
  final DateTime birthDate;
}

/// Field errors for the create-profile form.
class AccountDraftErrors {
  const AccountDraftErrors({
    this.email,
    this.username,
    this.password,
    this.confirmPassword,
    this.birthDate,
  });

  final String? email;
  final String? username;
  final String? password;
  final String? confirmPassword;
  final String? birthDate;

  bool get hasErrors =>
      email != null ||
      username != null ||
      password != null ||
      confirmPassword != null ||
      birthDate != null;
}

/// Validates the account fields collected after signup or social login.
abstract final class AccountValidator {
  static final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static final _usernamePattern = RegExp(r'^[a-zA-Z0-9_]{3,20}$');

  static const minimumAge = 13;

  static AccountDraftErrors validate({
    required String email,
    required String username,
    required String password,
    required String confirmPassword,
    required DateTime? birthDate,
    DateTime? now,
  }) {
    return AccountDraftErrors(
      email: _emailError(email),
      username: _usernameError(username),
      password: _passwordError(password),
      confirmPassword: _confirmPasswordError(password, confirmPassword),
      birthDate: _birthDateError(birthDate, now ?? DateTime.now()),
    );
  }

  static AccountDraft? parse({
    required String email,
    required String username,
    required String password,
    required String confirmPassword,
    required DateTime? birthDate,
    DateTime? now,
  }) {
    final errors = validate(
      email: email,
      username: username,
      password: password,
      confirmPassword: confirmPassword,
      birthDate: birthDate,
      now: now,
    );
    if (errors.hasErrors || birthDate == null) {
      return null;
    }
    return AccountDraft(
      email: email.trim(),
      username: username.trim(),
      password: password,
      birthDate: DateTime(birthDate.year, birthDate.month, birthDate.day),
    );
  }

  static AccountDraftErrors validateSocial({
    required String email,
    required String username,
    required DateTime? birthDate,
    DateTime? now,
  }) {
    return AccountDraftErrors(
      email: _emailError(email),
      username: _usernameError(username),
      birthDate: _birthDateError(birthDate, now ?? DateTime.now()),
    );
  }

  static AccountDraft? parseSocial({
    required String email,
    required String username,
    required DateTime? birthDate,
    DateTime? now,
  }) {
    final errors = validateSocial(
      email: email,
      username: username,
      birthDate: birthDate,
      now: now,
    );
    if (errors.hasErrors || birthDate == null) {
      return null;
    }
    return AccountDraft(
      email: email.trim(),
      username: username.trim(),
      password: '',
      birthDate: DateTime(birthDate.year, birthDate.month, birthDate.day),
    );
  }

  static DateTime? parseBirthDate(String value) {
    final match = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(value.trim());
    if (match == null) {
      return null;
    }
    final year = int.parse(match.group(1)!);
    final month = int.parse(match.group(2)!);
    final day = int.parse(match.group(3)!);
    final date = DateTime(year, month, day);
    if (date.year != year || date.month != month || date.day != day) {
      return null;
    }
    return date;
  }

  static String formatBirthDate(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year.toString().padLeft(4, '0')}-$month-$day';
  }

  static String suggestUsername({String? name, String? email}) {
    final source = (name ?? email?.split('@').first ?? '').trim();
    final cleaned = source.toLowerCase().replaceAll(RegExp(r'[^a-z0-9_]'), '');
    if (cleaned.length >= 3) {
      return cleaned.substring(0, cleaned.length.clamp(3, 20));
    }
    return cleaned;
  }

  static String? _emailError(String email) {
    final value = email.trim();
    if (value.isEmpty) {
      return 'Enter an email address';
    }
    if (!_emailPattern.hasMatch(value)) {
      return 'Enter a valid email address';
    }
    return null;
  }

  static String? _usernameError(String username) {
    final value = username.trim();
    if (value.isEmpty) {
      return 'Choose a username';
    }
    if (!_usernamePattern.hasMatch(value)) {
      return 'Use 3 to 20 letters, numbers, or underscores';
    }
    return null;
  }

  static String? _passwordError(String password) {
    if (password.isEmpty) {
      return 'Enter a password';
    }
    if (password.length < 8) {
      return 'Use at least 8 characters';
    }
    return null;
  }

  static String? _confirmPasswordError(
    String password,
    String confirmPassword,
  ) {
    if (confirmPassword.isEmpty) {
      return 'Confirm your password';
    }
    if (password != confirmPassword) {
      return 'Passwords do not match';
    }
    return null;
  }

  static String? _birthDateError(DateTime? birthDate, DateTime now) {
    if (birthDate == null) {
      return 'Enter your birth date';
    }
    final today = DateTime(now.year, now.month, now.day);
    final date = DateTime(birthDate.year, birthDate.month, birthDate.day);
    if (date.isAfter(today)) {
      return 'Birth date cannot be in the future';
    }
    var age = today.year - date.year;
    final hadBirthday =
        today.month > date.month ||
        (today.month == date.month && today.day >= date.day);
    if (!hadBirthday) {
      age -= 1;
    }
    if (age < minimumAge) {
      return 'You must be at least $minimumAge years old';
    }
    return null;
  }
}
