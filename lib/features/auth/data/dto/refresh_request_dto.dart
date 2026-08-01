/// Same body shape used by both `/refresh` and `/logout`.
class RefreshRequestDto {
  const RefreshRequestDto({required this.refreshToken});

  final String refreshToken;

  Map<String, Object?> toJson() {
    return <String, Object?>{'refreshToken': refreshToken};
  }
}
