import 'package:green_warrior_app/core/result/app_result.dart';
import 'package:green_warrior_app/features/auth/domain/entities/auth_session.dart';
import 'package:green_warrior_app/features/auth/domain/entities/auth_user.dart';
import 'package:green_warrior_app/features/auth/domain/entities/forgot_password_result.dart';
import 'package:green_warrior_app/features/auth/domain/entities/google_auth_result.dart';
import 'package:green_warrior_app/features/auth/domain/entities/google_registration_draft.dart';
import 'package:green_warrior_app/features/auth/domain/entities/nursery_registration.dart';

abstract interface class AuthRepository {
  Future<AppResult<NurseryRegistration>> registerNursery({
    required String email,
    required String password,
    required String nurseryName,
    required String contactPhone,
    required String addressLine,
    required String city,
  });

  Future<AppResult<AuthSession>> login({
    required String email,
    required String password,
  });

  Future<AppResult<ForgotPasswordResult>> requestPasswordReset({
    required String email,
  });

  Future<AppResult<void>> resetPassword({
    required String token,
    required String newPassword,
  });

  Future<AppResult<GoogleAuthResult>> signInWithGoogle();

  Future<AppResult<NurseryRegistration>> registerNurseryWithGoogle({
    required GoogleRegistrationDraft draft,
    required String nurseryName,
    required String contactPhone,
    required String addressLine,
    required String city,
  });

  /// Uses the refresh token already held in secure storage. Fails if none is
  /// stored, or if the stored token has been revoked/expired server-side —
  /// in the latter case the stored token and biometric-enabled flag are
  /// cleared as a side effect, matching the "fall back to password" contract.
  Future<AppResult<AuthSession>> refresh();

  /// Always clears local session state (stored refresh token, biometric
  /// flag, in-memory access token), even if the network call itself fails.
  Future<AppResult<void>> logout();

  Future<AppResult<AuthUser>> getCurrentUser();

  Future<AppResult<bool>> isBiometricAvailable();

  Future<AppResult<bool>> isBiometricEnabled();

  Future<AppResult<void>> enableBiometricSignIn();

  /// Authenticates via the device's biometric prompt, then performs the same
  /// refresh flow as [refresh] to obtain a fresh session.
  Future<AppResult<AuthSession>> signInWithBiometrics();

  /// True if a refresh token is present in secure storage. Does not validate
  /// it against the backend — used only to decide whether the "Sign in with
  /// biometric" button should be offered on cold start.
  Future<AppResult<bool>> hasStoredSession();
}
