import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:green_warrior_app/core/errors/app_failure.dart';
import 'package:green_warrior_app/features/auth/domain/use_cases/reset_password.dart';
import 'package:green_warrior_app/features/auth/presentation/state/reset_password_state.dart';
import 'package:green_warrior_app/features/auth/presentation/view_models/auth_dependencies.dart';

final resetPasswordViewModelProvider =
    NotifierProvider<ResetPasswordViewModel, ResetPasswordState>(
      ResetPasswordViewModel.new,
    );

class ResetPasswordViewModel extends Notifier<ResetPasswordState> {
  @override
  ResetPasswordState build() => const ResetPasswordState.initial();

  void reset() {
    state = const ResetPasswordState.initial();
  }

  Future<void> submit({
    required String token,
    required String newPassword,
    required String confirmPassword,
    required String passwordMismatchMessage,
  }) async {
    state = state.copyWith(
      status: ResetPasswordStatus.submitting,
      clearFailure: true,
    );

    if (newPassword != confirmPassword) {
      state = state.copyWith(
        status: ResetPasswordStatus.failure,
        failure: ValidationFailure(message: passwordMismatchMessage),
      );
      return;
    }

    final repository = ref.read(authRepositoryProvider);
    final result = await ResetPassword(repository)(
      token: token,
      newPassword: newPassword,
    );

    state = result.when(
      success: (_) => state.copyWith(status: ResetPasswordStatus.success),
      failure: (failure) {
        return state.copyWith(
          status: ResetPasswordStatus.failure,
          failure: failure,
        );
      },
    );
  }
}
