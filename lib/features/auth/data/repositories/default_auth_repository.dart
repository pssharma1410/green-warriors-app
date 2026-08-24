import 'package:dio/dio.dart';
import 'package:green_warrior_app/core/biometrics/biometric_auth.dart';
import 'package:green_warrior_app/core/errors/app_failure.dart';
import 'package:green_warrior_app/core/network/access_token_holder.dart';
import 'package:green_warrior_app/core/network/api_client.dart';
import 'package:green_warrior_app/core/network/network_failure_mapper.dart';
import 'package:green_warrior_app/core/result/app_result.dart';
import 'package:green_warrior_app/core/storage/secure_storage.dart';
import 'package:green_warrior_app/features/auth/data/dto/auth_response_dto.dart';
import 'package:green_warrior_app/features/auth/data/dto/forgot_password_request_dto.dart';
import 'package:green_warrior_app/features/auth/data/dto/google_auth_request_dto.dart';
import 'package:green_warrior_app/features/auth/data/dto/google_auth_response_dto.dart';
import 'package:green_warrior_app/features/auth/data/dto/google_registration_request_dto.dart';
import 'package:green_warrior_app/features/auth/data/dto/login_request_dto.dart';
import 'package:green_warrior_app/features/auth/data/dto/password_reset_response_dto.dart';
import 'package:green_warrior_app/features/auth/data/dto/refresh_request_dto.dart';
import 'package:green_warrior_app/features/auth/data/dto/register_request_dto.dart';
import 'package:green_warrior_app/features/auth/data/dto/register_response_dto.dart';
import 'package:green_warrior_app/features/auth/data/dto/reset_password_request_dto.dart';
import 'package:green_warrior_app/features/auth/data/dto/user_summary_dto.dart';
import 'package:green_warrior_app/features/auth/data/mappers/auth_response_mapper.dart';
import 'package:green_warrior_app/features/auth/data/mappers/register_response_mapper.dart';
import 'package:green_warrior_app/features/auth/data/mappers/user_summary_mapper.dart';
import 'package:green_warrior_app/features/auth/data/services/google_auth_service.dart';
import 'package:green_warrior_app/features/auth/domain/entities/auth_session.dart';
import 'package:green_warrior_app/features/auth/domain/entities/auth_user.dart';
import 'package:green_warrior_app/features/auth/domain/entities/forgot_password_result.dart';
import 'package:green_warrior_app/features/auth/domain/entities/google_auth_result.dart';
import 'package:green_warrior_app/features/auth/domain/entities/google_registration_draft.dart';
import 'package:green_warrior_app/features/auth/domain/entities/nursery_registration.dart';
import 'package:green_warrior_app/features/auth/domain/repositories/auth_repository.dart';

const _refreshTokenKey = 'auth.refreshToken';
const _biometricEnabledKey = 'auth.biometricEnabled';

final class DefaultAuthRepository implements AuthRepository {
  const DefaultAuthRepository({
    required ApiClient apiClient,
    required SecureStorage secureStorage,
    required BiometricAuth biometricAuth,
    required AccessTokenHolder accessTokenHolder,
    required GoogleAuthService googleAuthService,
  }) : _apiClient = apiClient,
       _secureStorage = secureStorage,
       _biometricAuth = biometricAuth,
       _accessTokenHolder = accessTokenHolder,
       _googleAuthService = googleAuthService;

  final ApiClient _apiClient;
  final SecureStorage _secureStorage;
  final BiometricAuth _biometricAuth;
  final AccessTokenHolder _accessTokenHolder;
  final GoogleAuthService _googleAuthService;

  @override
  Future<AppResult<NurseryRegistration>> registerNursery({
    required String email,
    required String password,
    required String nurseryName,
    required String contactPhone,
    required String addressLine,
    required String city,
  }) async {
    try {
      final response = await _apiClient.dio.post<Map<String, Object?>>(
        '/api/v1/auth/register',
        data: RegisterRequestDto(
          email: email,
          password: password,
          nurseryName: nurseryName,
          contactPhone: contactPhone,
          addressLine: addressLine,
          city: city,
        ).toJson(),
      );
      final dto = RegisterResponseDto.fromJson(response.data!);
      return AppSuccess<NurseryRegistration>(dto.toDomain());
    } on DioException catch (exception) {
      return AppFailureResult<NurseryRegistration>(_mapFailure(exception));
    }
  }

  @override
  Future<AppResult<AuthSession>> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _apiClient.dio.post<Map<String, Object?>>(
        '/api/v1/auth/login',
        data: LoginRequestDto(email: email, password: password).toJson(),
      );
      final session = AuthResponseDto.fromJson(response.data!).toDomain();
      await _persistSession(session);
      return AppSuccess<AuthSession>(session);
    } on DioException catch (exception) {
      return AppFailureResult<AuthSession>(_mapFailure(exception));
    }
  }

  @override
  Future<AppResult<ForgotPasswordResult>> requestPasswordReset({
    required String email,
  }) async {
    try {
      final response = await _apiClient.dio.post<Map<String, Object?>>(
        '/api/v1/auth/forgot-password',
        data: ForgotPasswordRequestDto(email: email).toJson(),
      );
      final dto = PasswordResetResponseDto.fromJson(response.data!);
      return AppSuccess<ForgotPasswordResult>(dto.toForgotPasswordResult());
    } on DioException catch (exception) {
      return AppFailureResult<ForgotPasswordResult>(_mapFailure(exception));
    } on Object catch (exception) {
      return AppFailureResult<ForgotPasswordResult>(
        UnexpectedFailure(
          message: 'Password reset request failed. Please try again.',
          cause: exception,
        ),
      );
    }
  }

  @override
  Future<AppResult<void>> resetPassword({
    required String token,
    required String newPassword,
  }) async {
    try {
      await _apiClient.dio.post<Map<String, Object?>>(
        '/api/v1/auth/reset-password',
        data: ResetPasswordRequestDto(
          token: token,
          newPassword: newPassword,
        ).toJson(),
      );
      return const AppSuccess<void>(null);
    } on DioException catch (exception) {
      return AppFailureResult<void>(_mapFailure(exception));
    }
  }

  @override
  Future<AppResult<GoogleAuthResult>> signInWithGoogle() async {
    final googleIdentityResult = await _googleAuthService.signIn();
    if (googleIdentityResult.isFailure) {
      return AppFailureResult<GoogleAuthResult>(
        (googleIdentityResult as AppFailureResult<FirebaseGoogleIdentity>)
            .failure,
      );
    }

    final googleIdentity =
        (googleIdentityResult as AppSuccess<FirebaseGoogleIdentity>).value;

    try {
      final response = await _apiClient.dio.post<Map<String, Object?>>(
        '/api/v1/auth/google/sign-in',
        data: GoogleAuthRequestDto(idToken: googleIdentity.idToken).toJson(),
      );
      final dto = GoogleAuthResponseDto.fromJson(response.data!);
      return switch (dto.status) {
        GoogleAuthResponseStatus.authenticated => await _authenticatedGoogle(
          dto,
        ),
        GoogleAuthResponseStatus.pendingApproval =>
          AppSuccess<GoogleAuthResult>(
            GoogleAuthPendingApproval(message: dto.message),
          ),
        GoogleAuthResponseStatus.registrationRequired =>
          AppSuccess<GoogleAuthResult>(
            GoogleAuthRegistrationRequired(
              GoogleRegistrationDraft(
                idToken: googleIdentity.idToken,
                email: dto.profile?.email ?? googleIdentity.email,
                displayName:
                    dto.profile?.displayName ?? googleIdentity.displayName,
                photoUrl: dto.profile?.photoUrl ?? googleIdentity.photoUrl,
              ),
            ),
          ),
      };
    } on DioException catch (exception) {
      return AppFailureResult<GoogleAuthResult>(_mapFailure(exception));
    } on Object catch (exception) {
      return AppFailureResult<GoogleAuthResult>(
        UnexpectedFailure(
          message: 'Google sign-in failed. Please try again.',
          cause: exception,
        ),
      );
    }
  }

  @override
  Future<AppResult<NurseryRegistration>> registerNurseryWithGoogle({
    required GoogleRegistrationDraft draft,
    required String nurseryName,
    required String contactPhone,
    required String addressLine,
    required String city,
  }) async {
    try {
      final response = await _apiClient.dio.post<Map<String, Object?>>(
        '/api/v1/auth/google/register',
        data: GoogleRegistrationRequestDto(
          idToken: draft.idToken,
          nurseryName: nurseryName,
          contactPhone: contactPhone,
          addressLine: addressLine,
          city: city,
        ).toJson(),
      );
      final dto = RegisterResponseDto.fromJson(response.data!);
      return AppSuccess<NurseryRegistration>(dto.toDomain());
    } on DioException catch (exception) {
      return AppFailureResult<NurseryRegistration>(_mapFailure(exception));
    }
  }

  @override
  Future<AppResult<AuthSession>> refresh() async {
    final storedTokenResult = await _secureStorage.read(_refreshTokenKey);
    if (storedTokenResult.isFailure) {
      return AppFailureResult<AuthSession>(
        (storedTokenResult as AppFailureResult<String?>).failure,
      );
    }
    final storedToken = (storedTokenResult as AppSuccess<String?>).value;
    if (storedToken == null) {
      return const AppFailureResult<AuthSession>(
        AuthenticationFailure(message: 'No stored session to refresh.'),
      );
    }

    try {
      final response = await _apiClient.dio.post<Map<String, Object?>>(
        '/api/v1/auth/refresh',
        data: RefreshRequestDto(refreshToken: storedToken).toJson(),
      );
      final session = AuthResponseDto.fromJson(response.data!).toDomain();
      await _persistSession(session);
      return AppSuccess<AuthSession>(session);
    } on DioException catch (exception) {
      // The stored token is no longer valid server-side: clear local session
      // state so the UI falls back to the password form, per the biometric
      // sign-in contract.
      await _clearLocalSession();
      return AppFailureResult<AuthSession>(_mapFailure(exception));
    }
  }

  @override
  Future<AppResult<void>> logout() async {
    final storedTokenResult = await _secureStorage.read(_refreshTokenKey);
    final storedToken = storedTokenResult is AppSuccess<String?>
        ? storedTokenResult.value
        : null;

    if (storedToken != null) {
      try {
        await _apiClient.dio.post<void>(
          '/api/v1/auth/logout',
          data: RefreshRequestDto(refreshToken: storedToken).toJson(),
        );
      } on DioException {
        // Best-effort: the backend's logout is idempotent by design and its
        // result doesn't change what we do locally either way.
      }
    }

    await _clearLocalSession();
    return const AppSuccess<void>(null);
  }

  @override
  Future<AppResult<AuthUser>> getCurrentUser() async {
    try {
      final response = await _apiClient.dio.get<Map<String, Object?>>(
        '/api/v1/auth/me',
      );
      final user = UserSummaryDto.fromJson(response.data!).toDomain();
      return AppSuccess<AuthUser>(user);
    } on DioException catch (exception) {
      return AppFailureResult<AuthUser>(_mapFailure(exception));
    }
  }

  @override
  Future<AppResult<bool>> isBiometricAvailable() =>
      _biometricAuth.isAvailable();

  @override
  Future<AppResult<bool>> isBiometricEnabled() async {
    final result = await _secureStorage.read(_biometricEnabledKey);
    return result.when(
      success: (value) => AppSuccess<bool>(value == 'true'),
      failure: AppFailureResult<bool>.new,
    );
  }

  @override
  Future<AppResult<void>> enableBiometricSignIn() {
    return _secureStorage.write(_biometricEnabledKey, 'true');
  }

  @override
  Future<AppResult<AuthSession>> signInWithBiometrics() async {
    final authResult = await _biometricAuth.authenticate(
      reason: 'Sign in to GreenWarriors',
    );
    if (authResult.isFailure) {
      return AppFailureResult<AuthSession>(
        (authResult as AppFailureResult<bool>).failure,
      );
    }
    final authenticated = (authResult as AppSuccess<bool>).value;
    if (!authenticated) {
      return const AppFailureResult<AuthSession>(
        AuthenticationFailure(
          message: 'Biometric authentication was not completed.',
        ),
      );
    }
    return refresh();
  }

  @override
  Future<AppResult<bool>> hasStoredSession() async {
    final result = await _secureStorage.read(_refreshTokenKey);
    return result.when(
      success: (value) => AppSuccess<bool>(value != null),
      failure: AppFailureResult<bool>.new,
    );
  }

  Future<void> _persistSession(AuthSession session) async {
    _accessTokenHolder.update(session.accessToken);
    await _secureStorage.write(_refreshTokenKey, session.refreshToken);
  }

  Future<AppResult<GoogleAuthResult>> _authenticatedGoogle(
    GoogleAuthResponseDto dto,
  ) async {
    final auth = dto.auth;
    if (auth == null) {
      return const AppFailureResult<GoogleAuthResult>(
        UnexpectedFailure(message: 'Google sign-in response was incomplete.'),
      );
    }
    final session = auth.toDomain();
    await _persistSession(session);
    return AppSuccess<GoogleAuthResult>(GoogleAuthAuthenticated(session));
  }

  Future<void> _clearLocalSession() async {
    _accessTokenHolder.update(null);
    await _secureStorage.delete(_refreshTokenKey);
    await _secureStorage.delete(_biometricEnabledKey);
  }

  AppFailure _mapFailure(DioException exception) {
    final mapped = NetworkFailureMapper.fromDioException(exception);
    final backendMessage = _extractBackendMessage(exception);
    if (backendMessage == null) {
      return mapped;
    }
    return switch (mapped) {
      NetworkFailure() => NetworkFailure(
        message: backendMessage,
        cause: exception,
      ),
      TimeoutFailure() => TimeoutFailure(
        message: backendMessage,
        cause: exception,
      ),
      AuthenticationFailure() => AuthenticationFailure(
        message: backendMessage,
        cause: exception,
      ),
      ValidationFailure() => ValidationFailure(
        message: backendMessage,
        cause: exception,
      ),
      StorageFailure() => StorageFailure(
        message: backendMessage,
        cause: exception,
      ),
      UnexpectedFailure() => UnexpectedFailure(
        message: backendMessage,
        cause: exception,
      ),
    };
  }

  /// The backend's error responses carry a curated, user-facing `message`
  /// field (e.g. distinguishing "pending approval" from "disabled"). Extract
  /// it when present rather than showing the generic mapped message.
  String? _extractBackendMessage(DioException exception) {
    final data = exception.response?.data;
    if (data is Map<String, Object?>) {
      final message = data['message'];
      if (message is String && message.isNotEmpty) {
        return message;
      }
    }
    return null;
  }
}
