import 'package:local_auth/local_auth.dart';

class AuthService {
  final LocalAuthentication _localAuth = LocalAuthentication();

  Future<bool> authenticateWithBiometrics() async {
    try {
      bool isAuthenticated = await _localAuth.authenticate(
        localizedReason: 'Please authenticate to access the app',
        options: AuthenticationOptions(biometricOnly: true),
      );
      return isAuthenticated;
    } catch (e) {
      return false;
    }
  }
}
