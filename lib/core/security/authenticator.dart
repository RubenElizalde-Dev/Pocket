import 'package:local_auth/local_auth.dart';

enum AuthResult { success, failed, unavailable }

abstract class Authenticator {
  Future<bool> isAvailable();

  Future<AuthResult> authenticate();
}

class DeviceAuthenticator implements Authenticator {
  DeviceAuthenticator([LocalAuthentication? auth])
    : _auth = auth ?? LocalAuthentication();

  final LocalAuthentication _auth;

  @override
  Future<bool> isAvailable() async {
    try {
      return await _auth.isDeviceSupported();
    } catch (_) {
      return false;
    }
  }

  @override
  Future<AuthResult> authenticate() async {
    try {
      final ok = await _auth.authenticate(
        localizedReason: 'Desbloquea Pocket para ver tus datos',
        persistAcrossBackgrounding: true,
      );
      return ok ? AuthResult.success : AuthResult.failed;
    } on LocalAuthException catch (e) {
      if (e.code == LocalAuthExceptionCode.noCredentialsSet ||
          e.code == LocalAuthExceptionCode.noBiometricHardware) {
        return AuthResult.unavailable;
      }
      return AuthResult.failed;
    } catch (_) {
      return AuthResult.failed;
    }
  }
}
