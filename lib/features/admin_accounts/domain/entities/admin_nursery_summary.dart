class AdminNurserySummary {
  const AdminNurserySummary({
    required this.id,
    required this.nurseryName,
    this.contactPhone,
    this.addressLine,
    this.city,
  });

  final String id;
  final String nurseryName;
  final String? contactPhone;
  final String? addressLine;
  final String? city;
}
