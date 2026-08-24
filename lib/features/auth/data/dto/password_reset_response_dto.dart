import 'package:green_warrior_app/features/auth/domain/entities/forgot_password_result.dart';

enum PasswordResetResponseStatus {
  resetLinkSent,
  googleSignInRequired,
  passwordReset,
}

class PasswordResetResponseDto {
  const PasswordResetResponseDto({required this.status, required this.message});

  factory PasswordResetResponseDto.fromJson(Map<String, Object?> json) {
    return PasswordResetResponseDto(
      status: _parseStatus(json['status']! as String),
      message: json['message']! as String,
    );
  }

  final PasswordResetResponseStatus status;
  final String message;

  ForgotPasswordResult toForgotPasswordResult() {
    return ForgotPasswordResult(
      outcome: switch (status) {
        PasswordResetResponseStatus.resetLinkSent =>
          ForgotPasswordOutcome.resetLinkSent,
        PasswordResetResponseStatus.googleSignInRequired =>
          ForgotPasswordOutcome.googleSignInRequired,
        PasswordResetResponseStatus.passwordReset =>
          ForgotPasswordOutcome.resetLinkSent,
      },
      message: message,
    );
  }

  static PasswordResetResponseStatus _parseStatus(String value) {
    return switch (value) {
      'RESET_LINK_SENT' => PasswordResetResponseStatus.resetLinkSent,
      'GOOGLE_SIGN_IN_REQUIRED' =>
        PasswordResetResponseStatus.googleSignInRequired,
      'PASSWORD_RESET' => PasswordResetResponseStatus.passwordReset,
      _ => throw FormatException('Unknown password reset status: $value'),
    };
  }
}
