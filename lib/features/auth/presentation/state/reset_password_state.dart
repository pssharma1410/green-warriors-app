import 'package:green_warrior_app/core/errors/app_failure.dart';

enum ResetPasswordStatus { initial, submitting, success, failure }

class ResetPasswordState {
  const ResetPasswordState({required this.status, this.failure});

  const ResetPasswordState.initial()
    : status = ResetPasswordStatus.initial,
      failure = null;

  final ResetPasswordStatus status;
  final AppFailure? failure;

  ResetPasswordState copyWith({
    ResetPasswordStatus? status,
    AppFailure? failure,
    bool clearFailure = false,
  }) {
    return ResetPasswordState(
      status: status ?? this.status,
      failure: clearFailure ? null : failure ?? this.failure,
    );
  }
}
