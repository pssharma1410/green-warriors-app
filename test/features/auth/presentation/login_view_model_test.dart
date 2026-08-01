import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:green_warrior_app/app/auth/auth_status_provider.dart';
import 'package:green_warrior_app/core/result/app_result.dart';
import 'package:green_warrior_app/features/auth/domain/entities/auth_session.dart';
import 'package:green_warrior_app/features/auth/domain/entities/google_auth_result.dart';
import 'package:green_warrior_app/features/auth/presentation/state/login_state.dart';
import 'package:green_warrior_app/features/auth/presentation/view_models/auth_dependencies.dart';
import 'package:green_warrior_app/features/auth/presentation/view_models/login_view_model.dart';

import '../../../helpers/fake_auth_repository.dart';

void main() {
  test(
    'successful login authenticates and offers biometric when available and not enabled',
    () async {
      final container = ProviderContainer(
        overrides: <Override>[
          authRepositoryProvider.overrideWithValue(
            FakeAuthRepository(
              biometricAvailableResult: const AppSuccess<bool>(true),
              biometricEnabledResult: const AppSuccess<bool>(false),
            ),
          ),
        ],
      );
      addTearDown(container.dispose);

      await container
          .read(loginViewModelProvider.notifier)
          .submit(email: 'nursery@example.com', password: 'password');

      final state = container.read(loginViewModelProvider);
      expect(state.status, LoginStatus.success);
      expect(state.session, isNotNull);
      expect(state.showBiometricOffer, isTrue);
      expect(container.read(authStatusProvider), AuthStatus.authenticated);
    },
  );

  test(
    'successful login does not offer biometric when already enabled',
    () async {
      final container = ProviderContainer(
        overrides: <Override>[
          authRepositoryProvider.overrideWithValue(
            FakeAuthRepository(
              biometricEnabledResult: const AppSuccess<bool>(true),
            ),
          ),
        ],
      );
      addTearDown(container.dispose);

      await container
          .read(loginViewModelProvider.notifier)
          .submit(email: 'nursery@example.com', password: 'password');

      expect(
        container.read(loginViewModelProvider).showBiometricOffer,
        isFalse,
      );
    },
  );

  test('failed login surfaces the backend failure message untouched', () async {
    final container = ProviderContainer(
      overrides: <Override>[
        authRepositoryProvider.overrideWithValue(
          FakeAuthRepository(
            loginResult: const AppFailureResult<AuthSession>(
              invalidCredentialsFailure,
            ),
          ),
        ),
      ],
    );
    addTearDown(container.dispose);

    await container
        .read(loginViewModelProvider.notifier)
        .submit(email: 'nursery@example.com', password: 'wrong');

    final state = container.read(loginViewModelProvider);
    expect(state.status, LoginStatus.failure);
    expect(state.failure?.message, invalidCredentialsFailure.message);
    expect(container.read(authStatusProvider), isNot(AuthStatus.authenticated));
  });

  test('login pending approval surfaces the distinguishing message', () async {
    final container = ProviderContainer(
      overrides: <Override>[
        authRepositoryProvider.overrideWithValue(
          FakeAuthRepository(
            loginResult: const AppFailureResult<AuthSession>(
              pendingApprovalFailure,
            ),
          ),
        ),
      ],
    );
    addTearDown(container.dispose);

    await container
        .read(loginViewModelProvider.notifier)
        .submit(email: 'nursery@example.com', password: 'password');

    expect(
      container.read(loginViewModelProvider).status,
      LoginStatus.pendingApproval,
    );
    expect(container.read(authStatusProvider), isNot(AuthStatus.authenticated));
  });

  test(
    'biometric sign-in success authenticates without a biometric offer',
    () async {
      final container = ProviderContainer(
        overrides: <Override>[
          authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
        ],
      );
      addTearDown(container.dispose);

      await container
          .read(loginViewModelProvider.notifier)
          .signInWithBiometric();

      final state = container.read(loginViewModelProvider);
      expect(state.status, LoginStatus.success);
      expect(state.showBiometricOffer, isFalse);
      expect(container.read(authStatusProvider), AuthStatus.authenticated);
    },
  );

  test(
    'google sign-in success authenticates without biometric offer',
    () async {
      final container = ProviderContainer(
        overrides: <Override>[
          authRepositoryProvider.overrideWithValue(
            FakeAuthRepository(
              googleSignInResult: const AppSuccess<GoogleAuthResult>(
                GoogleAuthAuthenticated(testAuthSession),
              ),
            ),
          ),
        ],
      );
      addTearDown(container.dispose);

      await container.read(loginViewModelProvider.notifier).signInWithGoogle();

      final state = container.read(loginViewModelProvider);
      expect(state.status, LoginStatus.success);
      expect(state.session, testAuthSession);
      expect(state.showBiometricOffer, isFalse);
      expect(container.read(authStatusProvider), AuthStatus.authenticated);
    },
  );

  test('google sign-in for new user exposes registration draft', () async {
    final container = ProviderContainer(
      overrides: <Override>[
        authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
      ],
    );
    addTearDown(container.dispose);

    await container.read(loginViewModelProvider.notifier).signInWithGoogle();

    final state = container.read(loginViewModelProvider);
    expect(state.status, LoginStatus.registrationRequired);
    expect(state.googleRegistrationDraft, testGoogleRegistrationDraft);
    expect(container.read(authStatusProvider), isNot(AuthStatus.authenticated));
  });

  test('biometric sign-in failure does not authenticate', () async {
    final container = ProviderContainer(
      overrides: <Override>[
        authRepositoryProvider.overrideWithValue(
          FakeAuthRepository(
            biometricSignInResult: const AppFailureResult<AuthSession>(
              invalidCredentialsFailure,
            ),
          ),
        ),
      ],
    );
    addTearDown(container.dispose);

    await container.read(loginViewModelProvider.notifier).signInWithBiometric();

    final state = container.read(loginViewModelProvider);
    expect(state.status, LoginStatus.failure);
    expect(container.read(authStatusProvider), isNot(AuthStatus.authenticated));
  });

  test(
    'biometric button visibility requires stored session, enabled flag, and device support',
    () async {
      final container = ProviderContainer(
        overrides: <Override>[
          authRepositoryProvider.overrideWithValue(
            FakeAuthRepository(
              hasStoredSessionResult: const AppSuccess<bool>(true),
              biometricEnabledResult: const AppSuccess<bool>(true),
              biometricAvailableResult: const AppSuccess<bool>(true),
            ),
          ),
        ],
      );
      addTearDown(container.dispose);

      await container
          .read(loginViewModelProvider.notifier)
          .checkBiometricButtonVisibility();

      expect(
        container.read(loginViewModelProvider).isBiometricButtonVisible,
        isTrue,
      );
    },
  );

  test('biometric button hidden when no stored session', () async {
    final container = ProviderContainer(
      overrides: <Override>[
        authRepositoryProvider.overrideWithValue(
          FakeAuthRepository(
            hasStoredSessionResult: const AppSuccess<bool>(false),
          ),
        ),
      ],
    );
    addTearDown(container.dispose);

    await container
        .read(loginViewModelProvider.notifier)
        .checkBiometricButtonVisibility();

    expect(
      container.read(loginViewModelProvider).isBiometricButtonVisible,
      isFalse,
    );
  });
}
