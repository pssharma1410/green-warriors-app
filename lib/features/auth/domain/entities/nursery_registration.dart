import 'package:green_warrior_app/features/auth/domain/entities/user_account_status.dart';

class NurseryRegistration {
  const NurseryRegistration({
    required this.id,
    required this.email,
    required this.status,
    required this.message,
  });

  final String id;
  final String email;
  final UserAccountStatus status;
  final String message;
}
