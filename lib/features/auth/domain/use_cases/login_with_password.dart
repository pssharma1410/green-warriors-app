import 'package:green_warrior_app/core/result/app_result.dart';
import 'package:green_warrior_app/features/auth/domain/entities/auth_session.dart';
import 'package:green_warrior_app/features/auth/domain/repositories/auth_repository.dart';

final class LoginWithPassword {
  const LoginWithPassword(this._repository);

  final AuthRepository _repository;

  Future<AppResult<AuthSession>> call({
    required String email,
    required String password,
  }) {
    return _repository.login(email: email, password: password);
  }
}
