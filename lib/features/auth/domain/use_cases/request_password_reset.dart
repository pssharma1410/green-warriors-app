import 'package:green_warrior_app/core/result/app_result.dart';
import 'package:green_warrior_app/features/auth/domain/entities/forgot_password_result.dart';
import 'package:green_warrior_app/features/auth/domain/repositories/auth_repository.dart';

final class RequestPasswordReset {
  const RequestPasswordReset(this._repository);

  final AuthRepository _repository;

  Future<AppResult<ForgotPasswordResult>> call({required String email}) {
    return _repository.requestPasswordReset(email: email);
  }
}
