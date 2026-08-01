import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:green_warrior_app/features/auth/domain/repositories/auth_repository.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  throw StateError('AuthRepository must be overridden by the app shell.');
});
