import 'package:les_cayes/auth/auth_identity.dart';

/// Login operations used by the UI.
abstract class AuthClient {
  Future<AuthProviders> fetchProviders();

  Future<Uri> startLogin(String provider);
}
