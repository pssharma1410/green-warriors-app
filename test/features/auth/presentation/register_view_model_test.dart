import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:green_warrior_app/core/result/app_result.dart';
import 'package:green_warrior_app/features/auth/domain/entities/nursery_registration.dart';
import 'package:green_warrior_app/features/auth/domain/entities/user_account_status.dart';
import 'package:green_warrior_app/features/auth/presentation/state/register_state.dart';
import 'package:green_warrior_app/features/auth/presentation/view_models/auth_dependencies.dart';
import 'package:green_warrior_app/features/auth/presentation/view_models/register_view_model.dart';

import '../../../helpers/fake_auth_repository.dart';

void main() {
  test(
    'successful registration reports pending approval, not an authenticated session',
    () async {
      final container = ProviderContainer(
        overrides: <Override>[
          authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
        ],
      );
      addTearDown(container.dispose);

      await container
          .read(registerViewModelProvider.notifier)
          .submit(
            email: 'new@nursery.com',
            password: 'password',
            nurseryName: 'Green Leaf',
            contactPhone: '+1',
            addressLine: 'Address',
            city: 'City',
          );

      final state = container.read(registerViewModelProvider);
      expect(state.status, RegisterStatus.success);
      expect(state.registration?.status, UserAccountStatus.pendingApproval);
    },
  );

  test(
    'duplicate email registration surfaces the backend failure message',
    () async {
      final container = ProviderContainer(
        overrides: <Override>[
          authRepositoryProvider.overrideWithValue(
            FakeAuthRepository(
              registerResult: const AppFailureResult<NurseryRegistration>(
                duplicateEmailFailure,
              ),
            ),
          ),
        ],
      );
      addTearDown(container.dispose);

      await container
          .read(registerViewModelProvider.notifier)
          .submit(
            email: 'existing@nursery.com',
            password: 'password',
            nurseryName: 'Green Leaf',
            contactPhone: '+1',
            addressLine: 'Address',
            city: 'City',
          );

      final state = container.read(registerViewModelProvider);
      expect(state.status, RegisterStatus.failure);
      expect(state.failure?.message, duplicateEmailFailure.message);
    },
  );

  test(
    'google registration submits draft and reports pending approval',
    () async {
      final container = ProviderContainer(
        overrides: <Override>[
          authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
        ],
      );
      addTearDown(container.dispose);

      await container
          .read(registerViewModelProvider.notifier)
          .submit(
            email: testGoogleRegistrationDraft.email,
            password: '',
            nurseryName: 'Green Leaf',
            contactPhone: '+1',
            addressLine: 'Address',
            city: 'City',
            googleDraft: testGoogleRegistrationDraft,
          );

      final state = container.read(registerViewModelProvider);
      expect(state.status, RegisterStatus.success);
      expect(state.registration?.status, UserAccountStatus.pendingApproval);
    },
  );
}
