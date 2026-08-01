import 'package:green_warrior_app/core/errors/app_failure.dart';
import 'package:green_warrior_app/features/auth/domain/entities/nursery_registration.dart';

enum RegisterStatus { initial, submitting, success, failure }

class RegisterState {
  const RegisterState({required this.status, this.registration, this.failure});

  const RegisterState.initial()
    : status = RegisterStatus.initial,
      registration = null,
      failure = null;

  final RegisterStatus status;
  final NurseryRegistration? registration;
  final AppFailure? failure;

  RegisterState copyWith({
    RegisterStatus? status,
    NurseryRegistration? registration,
    AppFailure? failure,
    bool clearFailure = false,
  }) {
    return RegisterState(
      status: status ?? this.status,
      registration: registration ?? this.registration,
      failure: clearFailure ? null : failure ?? this.failure,
    );
  }
}
