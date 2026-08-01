class GoogleProfileDto {
  const GoogleProfileDto({
    required this.email,
    this.displayName,
    this.photoUrl,
  });

  factory GoogleProfileDto.fromJson(Map<String, Object?> json) {
    return GoogleProfileDto(
      email: json['email']! as String,
      displayName: json['displayName'] as String?,
      photoUrl: json['photoUrl'] as String?,
    );
  }

  final String email;
  final String? displayName;
  final String? photoUrl;
}
