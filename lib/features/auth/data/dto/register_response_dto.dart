class RegisterResponseDto {
  const RegisterResponseDto({
    required this.id,
    required this.email,
    required this.status,
    required this.message,
  });

  factory RegisterResponseDto.fromJson(Map<String, Object?> json) {
    return RegisterResponseDto(
      id: json['id']! as String,
      email: json['email']! as String,
      status: json['status']! as String,
      message: json['message']! as String,
    );
  }

  final String id;
  final String email;
  final String status;
  final String message;
}
