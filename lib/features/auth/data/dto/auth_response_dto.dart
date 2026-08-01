import 'package:green_warrior_app/features/auth/data/dto/user_summary_dto.dart';

class AuthResponseDto {
  const AuthResponseDto({
    required this.accessToken,
    required this.refreshToken,
    required this.tokenType,
    required this.expiresIn,
    required this.user,
  });

  factory AuthResponseDto.fromJson(Map<String, Object?> json) {
    return AuthResponseDto(
      accessToken: json['accessToken']! as String,
      refreshToken: json['refreshToken']! as String,
      tokenType: json['tokenType']! as String,
      expiresIn: json['expiresIn']! as int,
      user: UserSummaryDto.fromJson(json['user']! as Map<String, Object?>),
    );
  }

  final String accessToken;
  final String refreshToken;
  final String tokenType;
  final int expiresIn;
  final UserSummaryDto user;
}
