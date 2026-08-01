class GoogleRegistrationRequestDto {
  const GoogleRegistrationRequestDto({
    required this.idToken,
    required this.nurseryName,
    required this.contactPhone,
    required this.addressLine,
    required this.city,
  });

  final String idToken;
  final String nurseryName;
  final String contactPhone;
  final String addressLine;
  final String city;

  Map<String, Object?> toJson() {
    return <String, Object?>{
      'idToken': idToken,
      'nurseryName': nurseryName,
      'contactPhone': contactPhone,
      'addressLine': addressLine,
      'city': city,
    };
  }
}
