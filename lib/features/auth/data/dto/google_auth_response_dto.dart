import 'package:green_warrior_app/features/auth/data/dto/auth_response_dto.dart';
import 'package:green_warrior_app/features/auth/data/dto/google_profile_dto.dart';

enum GoogleAuthResponseStatus {
  authenticated,
  pendingApproval,
  registrationRequired,
}

class GoogleAuthResponseDto {
  const GoogleAuthResponseDto({
    required this.status,
    required this.message,
    this.auth,
    this.profile,
  });

  factory GoogleAuthResponseDto.fromJson(Map<String, Object?> json) {
    return GoogleAuthResponseDto(
      status: _parseStatus(json['status']! as String),
      message: json['message']! as String,
      auth: json['auth'] == null
          ? null
          : AuthResponseDto.fromJson(json['auth']! as Map<String, Object?>),
      profile: json['profile'] == null
          ? null
          : GoogleProfileDto.fromJson(json['profile']! as Map<String, Object?>),
    );
  }

  final GoogleAuthResponseStatus status;
  final String message;
  final AuthResponseDto? auth;
  final GoogleProfileDto? profile;

  static GoogleAuthResponseStatus _parseStatus(String value) {
    return switch (value) {
      'AUTHENTICATED' => GoogleAuthResponseStatus.authenticated,
      'PENDING_APPROVAL' => GoogleAuthResponseStatus.pendingApproval,
      'REGISTRATION_REQUIRED' => GoogleAuthResponseStatus.registrationRequired,
      _ => throw FormatException('Unknown Google auth status: $value'),
    };
  }
}
