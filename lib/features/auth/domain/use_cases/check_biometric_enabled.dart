import 'package:green_warrior_app/core/result/app_result.dart';
import 'package:green_warrior_app/features/auth/domain/repositories/auth_repository.dart';

final class CheckBiometricEnabled {
  const CheckBiometricEnabled(this._repository);

  final AuthRepository _repository;

  Future<AppResult<bool>> call() => _repository.isBiometricEnabled();
}
