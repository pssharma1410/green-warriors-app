import 'package:green_warrior_app/core/errors/app_failure.dart';
import 'package:green_warrior_app/features/auth/domain/entities/forgot_password_result.dart';

enum ForgotPasswordStatus { initial, submitting, success, failure }

class ForgotPasswordState {
  const ForgotPasswordState({required this.status, this.result, this.failure});

  const ForgotPasswordState.initial()
    : status = ForgotPasswordStatus.initial,
      result = null,
      failure = null;

  final ForgotPasswordStatus status;
  final ForgotPasswordResult? result;
  final AppFailure? failure;

  ForgotPasswordState copyWith({
    ForgotPasswordStatus? status,
    ForgotPasswordResult? result,
    AppFailure? failure,
    bool clearResult = false,
    bool clearFailure = false,
  }) {
    return ForgotPasswordState(
      status: status ?? this.status,
      result: clearResult ? null : result ?? this.result,
      failure: clearFailure ? null : failure ?? this.failure,
    );
  }
}
