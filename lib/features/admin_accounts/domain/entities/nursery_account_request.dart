class NurseryAccountRequest {
  const NurseryAccountRequest({
    required this.userId,
    required this.email,
    required this.status,
    required this.nurseryName,
    this.nurseryId,
    this.contactPhone,
    this.addressLine,
    this.city,
    this.createdAt,
  });

  final String userId;
  final String? nurseryId;
  final String email;
  final String status;
  final String nurseryName;
  final String? contactPhone;
  final String? addressLine;
  final String? city;
  final DateTime? createdAt;
}
