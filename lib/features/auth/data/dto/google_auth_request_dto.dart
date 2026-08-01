class GoogleAuthRequestDto {
  const GoogleAuthRequestDto({required this.idToken});

  final String idToken;

  Map<String, Object?> toJson() {
    return <String, Object?>{'idToken': idToken};
  }
}
