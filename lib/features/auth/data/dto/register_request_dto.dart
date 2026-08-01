class RegisterRequestDto {
  const RegisterRequestDto({
    required this.email,
    required this.password,
    required this.nurseryName,
    required this.contactPhone,
    required this.addressLine,
    required this.city,
  });

  final String email;
  final String password;
  final String nurseryName;
  final String contactPhone;
  final String addressLine;
  final String city;

  Map<String, Object?> toJson() {
    return <String, Object?>{
      'email': email,
      'password': password,
      'nurseryName': nurseryName,
      'contactPhone': contactPhone,
      'addressLine': addressLine,
      'city': city,
    };
  }
}
