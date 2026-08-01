import 'package:green_warrior_app/features/auth/data/dto/register_response_dto.dart';
import 'package:green_warrior_app/features/auth/domain/entities/nursery_registration.dart';
import 'package:green_warrior_app/features/auth/domain/entities/user_account_status.dart';

extension RegisterResponseMapper on RegisterResponseDto {
  NurseryRegistration toDomain() {
    return NurseryRegistration(
      id: id,
      email: email,
      status: UserAccountStatus.parse(status),
      message: message,
    );
  }
}
