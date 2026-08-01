import 'package:green_warrior_app/core/result/app_result.dart';
import 'package:green_warrior_app/features/auth/domain/entities/nursery_registration.dart';
import 'package:green_warrior_app/features/auth/domain/repositories/auth_repository.dart';

final class RegisterNursery {
  const RegisterNursery(this._repository);

  final AuthRepository _repository;

  Future<AppResult<NurseryRegistration>> call({
    required String email,
    required String password,
    required String nurseryName,
    required String contactPhone,
    required String addressLine,
    required String city,
  }) {
    return _repository.registerNursery(
      email: email,
      password: password,
      nurseryName: nurseryName,
      contactPhone: contactPhone,
      addressLine: addressLine,
      city: city,
    );
  }
}
