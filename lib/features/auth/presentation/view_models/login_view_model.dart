import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:green_warrior_app/app/auth/auth_status_provider.dart';
import 'package:green_warrior_app/core/errors/app_failure.dart';
import 'package:green_warrior_app/core/result/app_result.dart';
import 'package:green_warrior_app/features/auth/domain/entities/google_auth_result.dart';
import 'package:green_warrior_app/features/auth/domain/use_cases/check_biometric_availability.dart';
import 'package:green_warrior_app/features/auth/domain/use_cases/check_biometric_enabled.dart';
import 'package:green_warrior_app/features/auth/domain/use_cases/check_stored_session.dart';
import 'package:green_warrior_app/features/auth/domain/use_cases/enable_biometric_sign_in.dart';
import 'package:green_warrior_app/features/auth/domain/use_cases/login_with_password.dart';
import 'package:green_warrior_app/features/auth/domain/use_cases/sign_in_with_google.dart';
import 'package:green_warrior_app/features/auth/domain/use_cases/sign_in_with_biometrics.dart';
import 'package:green_warrior_app/features/auth/presentation/state/login_state.dart';
import 'package:green_warrior_app/features/auth/presentation/view_models/auth_dependencies.dart';

final loginViewModelProvider = NotifierProvider<LoginViewModel, LoginState>(
  LoginViewModel.new,
);

class LoginViewModel extends Notifier<LoginState> {
  @override
  LoginState build() => const LoginState.initial();

  /// Called once when the login page mounts, to decide whether the
  /// "Sign in with biometric" secondary button should be shown at all.
  Future<void> checkBiometricButtonVisibility() async {
    final repository = ref.read(authRepositoryProvider);

    final hasSession = await _resultToBool(CheckStoredSession(repository)());
    final enabled = await _resultToBool(CheckBiometricEnabled(repository)());
    final available = await _resultToBool(
      CheckBiometricAvailability(repository)(),
    );

    state = state.copyWith(
      isBiometricButtonVisible: hasSession && enabled && available,
    );
  }

  Future<void> submit({required String email, required String password}) async {
    state = state.copyWith(
      status: LoginStatus.submitting,
      clearFailure: true,
      clearGoogleRegistrationDraft: true,
    );

    final repository = ref.read(authRepositoryProvider);
    final result = await LoginWithPassword(repository)(
      email: email,
      password: password,
    );

    state = await result.when(
      success: (session) async {
        ref.read(authStatusProvider.notifier).markAuthenticated();
        final available = await _resultToBool(
          CheckBiometricAvailability(repository)(),
        );
        final alreadyEnabled = await _resultToBool(
          CheckBiometricEnabled(repository)(),
        );
        return state.copyWith(
          status: LoginStatus.success,
          session: session,
          showBiometricOffer: available && !alreadyEnabled,
        );
      },
      failure: (failure) async {
        if (_isPendingApprovalFailure(failure.message)) {
          return state.copyWith(
            status: LoginStatus.pendingApproval,
            failure: failure,
          );
        }
        return state.copyWith(status: LoginStatus.failure, failure: failure);
      },
    );
  }

  Future<void> confirmEnableBiometric() async {
    final repository = ref.read(authRepositoryProvider);
    await EnableBiometricSignIn(repository)();
    state = state.copyWith(showBiometricOffer: false);
  }

  void declineBiometricOffer() {
    state = state.copyWith(showBiometricOffer: false);
  }

  void clearFailure() {
    if (state.failure == null) {
      return;
    }
    state = state.copyWith(status: LoginStatus.initial, clearFailure: true);
  }

  Future<void> signInWithBiometric() async {
    state = state.copyWith(status: LoginStatus.submitting, clearFailure: true);

    final repository = ref.read(authRepositoryProvider);
    final result = await SignInWithBiometrics(repository)();

    state = result.when(
      success: (session) {
        ref.read(authStatusProvider.notifier).markAuthenticated();
        return state.copyWith(status: LoginStatus.success, session: session);
      },
      failure: (failure) {
        return state.copyWith(status: LoginStatus.failure, failure: failure);
      },
    );
  }

  Future<void> signInWithGoogle() async {
    state = state.copyWith(
      status: LoginStatus.submitting,
      clearFailure: true,
      clearGoogleRegistrationDraft: true,
    );

    final repository = ref.read(authRepositoryProvider);
    final result = await SignInWithGoogle(repository)();

    state = result.when(
      success: (googleResult) {
        return switch (googleResult) {
          GoogleAuthAuthenticated(session: final session) => () {
            ref.read(authStatusProvider.notifier).markAuthenticated();
            return state.copyWith(
              status: LoginStatus.success,
              session: session,
              showBiometricOffer: false,
            );
          }(),
          GoogleAuthPendingApproval(message: final message) => state.copyWith(
            status: LoginStatus.pendingApproval,
            failure: AuthenticationFailure(message: message),
          ),
          GoogleAuthRegistrationRequired(draft: final draft) => state.copyWith(
            status: LoginStatus.registrationRequired,
            googleRegistrationDraft: draft,
          ),
        };
      },
      failure: (failure) {
        return state.copyWith(status: LoginStatus.failure, failure: failure);
      },
    );
  }

  Future<bool> _resultToBool(Future<AppResult<bool>> pending) async {
    final result = await pending;
    return result.when(success: (value) => value, failure: (_) => false);
  }

  bool _isPendingApprovalFailure(String message) {
    final normalized = message.toLowerCase();
    return normalized.contains('pending') && normalized.contains('approval');
  }
}
