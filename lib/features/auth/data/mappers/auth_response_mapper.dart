import 'package:green_warrior_app/features/auth/data/dto/auth_response_dto.dart';
import 'package:green_warrior_app/features/auth/data/mappers/user_summary_mapper.dart';
import 'package:green_warrior_app/features/auth/domain/entities/auth_session.dart';

extension AuthResponseMapper on AuthResponseDto {
  AuthSession toDomain() {
    return AuthSession(
      accessToken: accessToken,
      refreshToken: refreshToken,
      expiresInSeconds: expiresIn,
      user: user.toDomain(),
    );
  }
}
