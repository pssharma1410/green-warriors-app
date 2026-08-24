import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:green_warrior_app/core/errors/app_failure.dart';
import 'package:green_warrior_app/core/result/app_result.dart';
import 'package:green_warrior_app/features/auth/domain/entities/forgot_password_result.dart';
import 'package:green_warrior_app/features/auth/presentation/state/forgot_password_state.dart';
import 'package:green_warrior_app/features/auth/presentation/state/reset_password_state.dart';
import 'package:green_warrior_app/features/auth/presentation/view_models/auth_dependencies.dart';
import 'package:green_warrior_app/features/auth/presentation/view_models/forgot_password_view_model.dart';
import 'package:green_warrior_app/features/auth/presentation/view_models/reset_password_view_model.dart';

import '../../../helpers/fake_auth_repository.dart';

void main() {
  test('forgot password reports Google-only outcome from repository', () async {
    final repository = FakeAuthRepository(
      requestPasswordResetResult: const AppSuccess<ForgotPasswordResult>(
        ForgotPasswordResult(
          outcome: ForgotPasswordOutcome.googleSignInRequired,
          message: 'This account was signed up using Google.',
        ),
      ),
    );
    final container = ProviderContainer(
      overrides: <Override>[
        authRepositoryProvider.overrideWithValue(repository),
      ],
    );
    addTearDown(container.dispose);

    await container
        .read(forgotPasswordViewModelProvider.notifier)
        .submit(email: 'nursery@example.com');

    final state = container.read(forgotPasswordViewModelProvider);
    expect(state.status, ForgotPasswordStatus.success);
    expect(state.result?.outcome, ForgotPasswordOutcome.googleSignInRequired);
    expect(repository.lastPasswordResetEmail, 'nursery@example.com');
  });

  test('reset password rejects mismatched passwords locally', () async {
    final container = ProviderContainer(
      overrides: <Override>[
        authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
      ],
    );
    addTearDown(container.dispose);

    await container
        .read(resetPasswordViewModelProvider.notifier)
        .submit(
          token: 'raw-token',
          newPassword: 'NewStrongPass1!',
          confirmPassword: 'OtherStrongPass1!',
          passwordMismatchMessage: 'Passwords do not match.',
        );

    final state = container.read(resetPasswordViewModelProvider);
    expect(state.status, ResetPasswordStatus.failure);
    expect(state.failure?.message, 'Passwords do not match.');
  });

  test('reset password submits matching password to repository', () async {
    final repository = FakeAuthRepository();
    final container = ProviderContainer(
      overrides: <Override>[
        authRepositoryProvider.overrideWithValue(repository),
      ],
    );
    addTearDown(container.dispose);

    await container
        .read(resetPasswordViewModelProvider.notifier)
        .submit(
          token: 'raw-token',
          newPassword: 'NewStrongPass1!',
          confirmPassword: 'NewStrongPass1!',
          passwordMismatchMessage: 'Passwords do not match.',
        );

    final state = container.read(resetPasswordViewModelProvider);
    expect(state.status, ResetPasswordStatus.success);
    expect(repository.lastResetToken, 'raw-token');
    expect(repository.lastResetPassword, 'NewStrongPass1!');
  });

  test('reset password surfaces backend failure', () async {
    final container = ProviderContainer(
      overrides: <Override>[
        authRepositoryProvider.overrideWithValue(
          FakeAuthRepository(
            resetPasswordResult: const AppFailureResult<void>(
              ValidationFailure(message: 'Password reset link is invalid.'),
            ),
          ),
        ),
      ],
    );
    addTearDown(container.dispose);

    await container
        .read(resetPasswordViewModelProvider.notifier)
        .submit(
          token: 'raw-token',
          newPassword: 'NewStrongPass1!',
          confirmPassword: 'NewStrongPass1!',
          passwordMismatchMessage: 'Passwords do not match.',
        );

    final state = container.read(resetPasswordViewModelProvider);
    expect(state.status, ResetPasswordStatus.failure);
    expect(state.failure?.message, 'Password reset link is invalid.');
  });
}
