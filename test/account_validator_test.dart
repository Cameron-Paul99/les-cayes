import 'package:flutter_test/flutter_test.dart';

import 'package:les_cayes/auth/account_draft.dart';

void main() {
  final now = DateTime(2027, 1, 1);

  test('accepts a complete adult profile', () {
    final draft = AccountValidator.parse(
      email: ' person@example.com ',
      username: 'person_1',
      password: 'password1',
      confirmPassword: 'password1',
      birthDate: DateTime(2000, 5, 4),
      now: now,
    );

    expect(draft, isNotNull);
    expect(draft!.email, 'person@example.com');
    expect(draft.username, 'person_1');
  });

  test('rejects invalid fields and underage birth dates', () {
    final errors = AccountValidator.validate(
      email: 'not-an-email',
      username: 'ab',
      password: 'short',
      confirmPassword: 'different',
      birthDate: DateTime(2018, 1, 2),
      now: now,
    );

    expect(errors.email, 'Enter a valid email address');
    expect(errors.username, 'Use 3 to 20 letters, numbers, or underscores');
    expect(errors.password, 'Use at least 8 characters');
    expect(errors.confirmPassword, 'Passwords do not match');
    expect(errors.birthDate, 'You must be at least 13 years old');
  });

  test('accepts social signup with username and birth date only', () {
    final draft = AccountValidator.parseSocial(
      email: 'person@example.com',
      username: 'personexample',
      birthDate: DateTime(2000, 5, 4),
      now: now,
    );

    expect(draft, isNotNull);
    expect(draft!.password, isEmpty);
    expect(draft.username, 'personexample');
  });

  test('parses and suggests values from social identity details', () {
    expect(AccountValidator.parseBirthDate('2001-02-03'), DateTime(2001, 2, 3));
    expect(AccountValidator.parseBirthDate('2001-13-03'), isNull);
    expect(
      AccountValidator.suggestUsername(
        name: 'Person Example',
        email: 'person@example.com',
      ),
      'personexample',
    );
  });
}
