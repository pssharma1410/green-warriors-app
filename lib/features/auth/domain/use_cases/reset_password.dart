import 'package:green_warrior_app/core/result/app_result.dart';
import 'package:green_warrior_app/features/auth/domain/repositories/auth_repository.dart';

final class ResetPassword {
  const ResetPassword(this._repository);

  final AuthRepository _repository;

  Future<AppResult<void>> call({
    required String token,
    required String newPassword,
  }) {
    return _repository.resetPassword(token: token, newPassword: newPassword);
  }
}
