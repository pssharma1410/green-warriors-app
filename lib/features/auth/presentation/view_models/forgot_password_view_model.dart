import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:green_warrior_app/features/auth/domain/use_cases/request_password_reset.dart';
import 'package:green_warrior_app/features/auth/presentation/state/forgot_password_state.dart';
import 'package:green_warrior_app/features/auth/presentation/view_models/auth_dependencies.dart';

final forgotPasswordViewModelProvider =
    NotifierProvider<ForgotPasswordViewModel, ForgotPasswordState>(
      ForgotPasswordViewModel.new,
    );

class ForgotPasswordViewModel extends Notifier<ForgotPasswordState> {
  @override
  ForgotPasswordState build() => const ForgotPasswordState.initial();

  void reset() {
    state = const ForgotPasswordState.initial();
  }

  Future<void> submit({required String email}) async {
    state = state.copyWith(
      status: ForgotPasswordStatus.submitting,
      clearFailure: true,
      clearResult: true,
    );

    final repository = ref.read(authRepositoryProvider);
    final result = await RequestPasswordReset(repository)(email: email);

    state = result.when(
      success: (resetResult) {
        return state.copyWith(
          status: ForgotPasswordStatus.success,
          result: resetResult,
        );
      },
      failure: (failure) {
        return state.copyWith(
          status: ForgotPasswordStatus.failure,
          failure: failure,
        );
      },
    );
  }
}
