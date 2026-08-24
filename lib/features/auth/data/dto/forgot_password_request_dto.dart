class ForgotPasswordRequestDto {
  const ForgotPasswordRequestDto({required this.email});

  final String email;

  Map<String, Object?> toJson() {
    return <String, Object?>{'email': email};
  }
}
