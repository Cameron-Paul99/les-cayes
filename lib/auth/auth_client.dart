import 'package:les_cayes/auth/auth_identity.dart';
import 'package:les_cayes/auth/user_account.dart';

/// Account operations used by the UI.
abstract class AuthClient {
  Future<AuthProviders> fetchProviders();

  Future<Uri> startLogin(String provider);

  Future<UserAccount> createUser({
    required String email,
    required String username,
    required String password,
    required String birthDate,
  });

  Future<UserAccount> signIn({
    required String login,
    required String password,
  });

  Future<UserAccount> updateProfile({
    required String id,
    String? username,
    String? birthDate,
  });
}
