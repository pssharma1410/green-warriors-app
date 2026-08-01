import 'package:green_warrior_app/core/result/app_result.dart';
import 'package:green_warrior_app/features/auth/domain/entities/google_registration_draft.dart';
import 'package:green_warrior_app/features/auth/domain/entities/nursery_registration.dart';
import 'package:green_warrior_app/features/auth/domain/repositories/auth_repository.dart';

class RegisterNurseryWithGoogle {
  const RegisterNurseryWithGoogle(this._repository);

  final AuthRepository _repository;

  Future<AppResult<NurseryRegistration>> call({
    required GoogleRegistrationDraft draft,
    required String nurseryName,
    required String contactPhone,
    required String addressLine,
    required String city,
  }) {
    return _repository.registerNurseryWithGoogle(
      draft: draft,
      nurseryName: nurseryName,
      contactPhone: contactPhone,
      addressLine: addressLine,
      city: city,
    );
  }
}
