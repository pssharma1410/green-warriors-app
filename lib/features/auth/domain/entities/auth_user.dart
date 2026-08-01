import 'package:green_warrior_app/features/auth/domain/entities/user_account_status.dart';
import 'package:green_warrior_app/features/auth/domain/entities/user_role.dart';

class AuthUser {
  const AuthUser({
    required this.id,
    required this.email,
    required this.role,
    required this.status,
    required this.preferredLanguage,
    this.nurseryName,
  });

  final String id;
  final String email;
  final UserRole role;
  final UserAccountStatus status;
  final String preferredLanguage;
  final String? nurseryName;
}
