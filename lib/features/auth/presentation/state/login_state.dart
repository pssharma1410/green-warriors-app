import 'package:green_warrior_app/core/errors/app_failure.dart';
import 'package:green_warrior_app/features/auth/domain/entities/auth_session.dart';
import 'package:green_warrior_app/features/auth/domain/entities/google_registration_draft.dart';

enum LoginStatus {
  initial,
  submitting,
  success,
  pendingApproval,
  registrationRequired,
  failure,
}

class LoginState {
  const LoginState({
    required this.status,
    this.session,
    this.googleRegistrationDraft,
    this.failure,
    this.isBiometricButtonVisible = false,
    this.showBiometricOffer = false,
  });

  const LoginState.initial()
    : status = LoginStatus.initial,
      session = null,
      googleRegistrationDraft = null,
      failure = null,
      isBiometricButtonVisible = false,
      showBiometricOffer = false;

  final LoginStatus status;
  final AuthSession? session;
  final GoogleRegistrationDraft? googleRegistrationDraft;
  final AppFailure? failure;

  /// Whether the "Sign in with biometric" secondary button should be shown
  /// at all (only when the device supports it AND a stored session exists).
  final bool isBiometricButtonVisible;

  /// Whether to show the "enable biometric sign-in?" offer dialog, set right
  /// after a successful password login.
  final bool showBiometricOffer;

  LoginState copyWith({
    LoginStatus? status,
    AuthSession? session,
    GoogleRegistrationDraft? googleRegistrationDraft,
    AppFailure? failure,
    bool? isBiometricButtonVisible,
    bool? showBiometricOffer,
    bool clearFailure = false,
    bool clearGoogleRegistrationDraft = false,
  }) {
    return LoginState(
      status: status ?? this.status,
      session: session ?? this.session,
      googleRegistrationDraft: clearGoogleRegistrationDraft
          ? null
          : googleRegistrationDraft ?? this.googleRegistrationDraft,
      failure: clearFailure ? null : failure ?? this.failure,
      isBiometricButtonVisible:
          isBiometricButtonVisible ?? this.isBiometricButtonVisible,
      showBiometricOffer: showBiometricOffer ?? this.showBiometricOffer,
    );
  }
}
