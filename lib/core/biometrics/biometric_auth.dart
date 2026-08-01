import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:green_warrior_app/core/errors/app_failure.dart';
import 'package:green_warrior_app/core/result/app_result.dart';
import 'package:local_auth/local_auth.dart';

abstract interface class BiometricAuth {
  Future<AppResult<bool>> isAvailable();

  Future<AppResult<bool>> authenticate({required String reason});
}

final class LocalAuthBiometricAuth implements BiometricAuth {
  LocalAuthBiometricAuth({LocalAuthentication? localAuth})
    : _localAuth = localAuth ?? LocalAuthentication();

  final LocalAuthentication _localAuth;

  @override
  Future<AppResult<bool>> isAvailable() async {
    try {
      final supported = await _localAuth.isDeviceSupported();
      final canCheck = await _localAuth.canCheckBiometrics;
      return AppSuccess<bool>(supported && canCheck);
    } on Object catch (error) {
      return AppFailureResult<bool>(
        UnexpectedFailure(
          message: 'Unable to check biometric support.',
          cause: error,
        ),
      );
    }
  }

  @override
  Future<AppResult<bool>> authenticate({required String reason}) async {
    try {
      final authenticated = await _localAuth.authenticate(
        localizedReason: reason,
        biometricOnly: true,
        persistAcrossBackgrounding: true,
      );
      return AppSuccess<bool>(authenticated);
    } on Object catch (error) {
      return AppFailureResult<bool>(
        UnexpectedFailure(
          message: 'Biometric authentication failed.',
          cause: error,
        ),
      );
    }
  }
}

final biometricAuthProvider = Provider<BiometricAuth>((ref) {
  throw StateError('BiometricAuth must be overridden by the app shell.');
});
