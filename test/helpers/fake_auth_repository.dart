import 'package:green_warrior_app/core/errors/app_failure.dart';
import 'package:green_warrior_app/core/result/app_result.dart';
import 'package:green_warrior_app/features/auth/domain/entities/auth_session.dart';
import 'package:green_warrior_app/features/auth/domain/entities/auth_user.dart';
import 'package:green_warrior_app/features/auth/domain/entities/forgot_password_result.dart';
import 'package:green_warrior_app/features/auth/domain/entities/google_auth_result.dart';
import 'package:green_warrior_app/features/auth/domain/entities/google_registration_draft.dart';
import 'package:green_warrior_app/features/auth/domain/entities/nursery_registration.dart';
import 'package:green_warrior_app/features/auth/domain/entities/user_account_status.dart';
import 'package:green_warrior_app/features/auth/domain/entities/user_role.dart';
import 'package:green_warrior_app/features/auth/domain/repositories/auth_repository.dart';

const testAuthUser = AuthUser(
  id: 'user-1',
  email: 'nursery@example.com',
  role: UserRole.nursery,
  status: UserAccountStatus.active,
  preferredLanguage: 'en',
  nurseryName: 'Test Nursery',
);

const testAuthSession = AuthSession(
  accessToken: 'access-token',
  refreshToken: 'refresh-token',
  expiresInSeconds: 900,
  user: testAuthUser,
);

const testNurseryRegistration = NurseryRegistration(
  id: 'user-1',
  email: 'nursery@example.com',
  status: UserAccountStatus.pendingApproval,
  message: 'pending approval',
);

const testGoogleRegistrationDraft = GoogleRegistrationDraft(
  idToken: 'firebase-id-token',
  email: 'nursery@example.com',
  displayName: 'Test Nursery',
);

/// Configurable fake used across auth view-model/widget tests. Every method
/// defaults to a successful, "happy path" result unless a test overrides it
/// via the constructor.
final class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({
    AppResult<NurseryRegistration>? registerResult,
    AppResult<AuthSession>? loginResult,
    AppResult<ForgotPasswordResult>? requestPasswordResetResult,
    AppResult<void>? resetPasswordResult,
    AppResult<GoogleAuthResult>? googleSignInResult,
    AppResult<NurseryRegistration>? googleRegisterResult,
    AppResult<AuthSession>? refreshResult,
    AppResult<void>? logoutResult,
    AppResult<AuthUser>? currentUserResult,
    AppResult<bool>? biometricAvailableResult,
    AppResult<bool>? biometricEnabledResult,
    AppResult<void>? enableBiometricResult,
    AppResult<AuthSession>? biometricSignInResult,
    AppResult<bool>? hasStoredSessionResult,
  }) : _registerResult =
           registerResult ??
           const AppSuccess<NurseryRegistration>(testNurseryRegistration),
       _loginResult =
           loginResult ?? const AppSuccess<AuthSession>(testAuthSession),
       _requestPasswordResetResult =
           requestPasswordResetResult ??
           const AppSuccess<ForgotPasswordResult>(
             ForgotPasswordResult(
               outcome: ForgotPasswordOutcome.resetLinkSent,
               message: 'If an account exists, a reset link has been sent.',
             ),
           ),
       _resetPasswordResult =
           resetPasswordResult ?? const AppSuccess<void>(null),
       _googleSignInResult =
           googleSignInResult ??
           const AppSuccess<GoogleAuthResult>(
             GoogleAuthRegistrationRequired(testGoogleRegistrationDraft),
           ),
       _googleRegisterResult =
           googleRegisterResult ??
           const AppSuccess<NurseryRegistration>(testNurseryRegistration),
       _refreshResult =
           refreshResult ?? const AppSuccess<AuthSession>(testAuthSession),
       _logoutResult = logoutResult ?? const AppSuccess<void>(null),
       _currentUserResult =
           currentUserResult ?? const AppSuccess<AuthUser>(testAuthUser),
       _biometricAvailableResult =
           biometricAvailableResult ?? const AppSuccess<bool>(true),
       _biometricEnabledResult =
           biometricEnabledResult ?? const AppSuccess<bool>(false),
       _enableBiometricResult =
           enableBiometricResult ?? const AppSuccess<void>(null),
       _biometricSignInResult =
           biometricSignInResult ??
           const AppSuccess<AuthSession>(testAuthSession),
       _hasStoredSessionResult =
           hasStoredSessionResult ?? const AppSuccess<bool>(true);

  final AppResult<NurseryRegistration> _registerResult;
  final AppResult<AuthSession> _loginResult;
  final AppResult<ForgotPasswordResult> _requestPasswordResetResult;
  final AppResult<void> _resetPasswordResult;
  final AppResult<GoogleAuthResult> _googleSignInResult;
  final AppResult<NurseryRegistration> _googleRegisterResult;
  final AppResult<AuthSession> _refreshResult;
  final AppResult<void> _logoutResult;
  final AppResult<AuthUser> _currentUserResult;
  final AppResult<bool> _biometricAvailableResult;
  final AppResult<bool> _biometricEnabledResult;
  final AppResult<void> _enableBiometricResult;
  final AppResult<AuthSession> _biometricSignInResult;
  final AppResult<bool> _hasStoredSessionResult;
  String? lastRegistrationContactPhone;
  String? lastPasswordResetEmail;
  String? lastResetToken;
  String? lastResetPassword;

  @override
  Future<AppResult<NurseryRegistration>> registerNursery({
    required String email,
    required String password,
    required String nurseryName,
    required String contactPhone,
    required String addressLine,
    required String city,
  }) async {
    lastRegistrationContactPhone = contactPhone;
    return _registerResult;
  }

  @override
  Future<AppResult<AuthSession>> login({
    required String email,
    required String password,
  }) async {
    return _loginResult;
  }

  @override
  Future<AppResult<ForgotPasswordResult>> requestPasswordReset({
    required String email,
  }) async {
    lastPasswordResetEmail = email;
    return _requestPasswordResetResult;
  }

  @override
  Future<AppResult<void>> resetPassword({
    required String token,
    required String newPassword,
  }) async {
    lastResetToken = token;
    lastResetPassword = newPassword;
    return _resetPasswordResult;
  }

  @override
  Future<AppResult<GoogleAuthResult>> signInWithGoogle() async {
    return _googleSignInResult;
  }

  @override
  Future<AppResult<NurseryRegistration>> registerNurseryWithGoogle({
    required GoogleRegistrationDraft draft,
    required String nurseryName,
    required String contactPhone,
    required String addressLine,
    required String city,
  }) async {
    lastRegistrationContactPhone = contactPhone;
    return _googleRegisterResult;
  }

  @override
  Future<AppResult<AuthSession>> refresh() async => _refreshResult;

  @override
  Future<AppResult<void>> logout() async => _logoutResult;

  @override
  Future<AppResult<AuthUser>> getCurrentUser() async => _currentUserResult;

  @override
  Future<AppResult<bool>> isBiometricAvailable() async =>
      _biometricAvailableResult;

  @override
  Future<AppResult<bool>> isBiometricEnabled() async => _biometricEnabledResult;

  @override
  Future<AppResult<void>> enableBiometricSignIn() async =>
      _enableBiometricResult;

  @override
  Future<AppResult<AuthSession>> signInWithBiometrics() async =>
      _biometricSignInResult;

  @override
  Future<AppResult<bool>> hasStoredSession() async => _hasStoredSessionResult;
}

const pendingApprovalFailure = AuthenticationFailure(
  message: 'Your account request is still pending GreenWarriors approval.',
);

const invalidCredentialsFailure = AuthenticationFailure(
  message: 'Invalid email or password.',
);

const duplicateEmailFailure = ValidationFailure(
  message: 'An account with this email already exists.',
);
