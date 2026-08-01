class UserSummaryDto {
  const UserSummaryDto({
    required this.id,
    required this.email,
    required this.role,
    required this.status,
    required this.preferredLanguage,
    this.nurseryName,
  });

  factory UserSummaryDto.fromJson(Map<String, Object?> json) {
    return UserSummaryDto(
      id: json['id']! as String,
      email: json['email']! as String,
      role: json['role']! as String,
      status: json['status']! as String,
      preferredLanguage: json['preferredLanguage']! as String,
      nurseryName: json['nurseryName'] as String?,
    );
  }

  final String id;
  final String email;
  final String role;
  final String status;
  final String preferredLanguage;
  final String? nurseryName;
}
