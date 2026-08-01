import 'package:green_warrior_app/core/result/app_result.dart';
import 'package:green_warrior_app/features/auth/domain/entities/google_auth_result.dart';
import 'package:green_warrior_app/features/auth/domain/repositories/auth_repository.dart';

class SignInWithGoogle {
  const SignInWithGoogle(this._repository);

  final AuthRepository _repository;

  Future<AppResult<GoogleAuthResult>> call() {
    return _repository.signInWithGoogle();
  }
}
