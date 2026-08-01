import 'package:green_warrior_app/features/auth/data/dto/user_summary_dto.dart';
import 'package:green_warrior_app/features/auth/domain/entities/auth_user.dart';
import 'package:green_warrior_app/features/auth/domain/entities/user_account_status.dart';
import 'package:green_warrior_app/features/auth/domain/entities/user_role.dart';

extension UserSummaryMapper on UserSummaryDto {
  AuthUser toDomain() {
    return AuthUser(
      id: id,
      email: email,
      role: UserRole.parse(role),
      status: UserAccountStatus.parse(status),
      preferredLanguage: preferredLanguage,
      nurseryName: nurseryName,
    );
  }
}
