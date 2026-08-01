import 'package:green_warrior_app/core/result/app_result.dart';
import 'package:green_warrior_app/features/auth/domain/entities/auth_session.dart';
import 'package:green_warrior_app/features/auth/domain/repositories/auth_repository.dart';

final class SignInWithBiometrics {
  const SignInWithBiometrics(this._repository);

  final AuthRepository _repository;

  Future<AppResult<AuthSession>> call() => _repository.signInWithBiometrics();
}
