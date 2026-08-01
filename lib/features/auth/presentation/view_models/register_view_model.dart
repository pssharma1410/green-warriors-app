import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:green_warrior_app/features/auth/domain/entities/google_registration_draft.dart';
import 'package:green_warrior_app/features/auth/domain/use_cases/register_nursery.dart';
import 'package:green_warrior_app/features/auth/domain/use_cases/register_nursery_with_google.dart';
import 'package:green_warrior_app/features/auth/presentation/state/register_state.dart';
import 'package:green_warrior_app/features/auth/presentation/view_models/auth_dependencies.dart';

final registerViewModelProvider =
    NotifierProvider<RegisterViewModel, RegisterState>(RegisterViewModel.new);

class RegisterViewModel extends Notifier<RegisterState> {
  @override
  RegisterState build() => const RegisterState.initial();

  void clearFailure() {
    if (state.failure == null) {
      return;
    }
    state = state.copyWith(status: RegisterStatus.initial, clearFailure: true);
  }

  Future<void> submit({
    required String email,
    required String password,
    required String nurseryName,
    required String contactPhone,
    required String addressLine,
    required String city,
    GoogleRegistrationDraft? googleDraft,
  }) async {
    state = state.copyWith(
      status: RegisterStatus.submitting,
      clearFailure: true,
    );

    final repository = ref.read(authRepositoryProvider);
    final result = googleDraft == null
        ? await RegisterNursery(repository)(
            email: email,
            password: password,
            nurseryName: nurseryName,
            contactPhone: contactPhone,
            addressLine: addressLine,
            city: city,
          )
        : await RegisterNurseryWithGoogle(repository)(
            draft: googleDraft,
            nurseryName: nurseryName,
            contactPhone: contactPhone,
            addressLine: addressLine,
            city: city,
          );

    state = result.when(
      success: (registration) {
        return state.copyWith(
          status: RegisterStatus.success,
          registration: registration,
        );
      },
      failure: (failure) {
        return state.copyWith(status: RegisterStatus.failure, failure: failure);
      },
    );
  }
}
