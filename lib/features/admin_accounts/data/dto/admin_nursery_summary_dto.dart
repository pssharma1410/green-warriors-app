import 'package:green_warrior_app/features/admin_accounts/domain/entities/admin_nursery_summary.dart';

class AdminNurserySummaryDto {
  const AdminNurserySummaryDto({
    required this.id,
    required this.nurseryName,
    this.contactPhone,
    this.addressLine,
    this.city,
  });

  factory AdminNurserySummaryDto.fromJson(Map<String, Object?> json) {
    return AdminNurserySummaryDto(
      id: json['id']! as String,
      nurseryName: json['nurseryName']! as String,
      contactPhone: json['contactPhone'] as String?,
      addressLine: json['addressLine'] as String?,
      city: json['city'] as String?,
    );
  }

  final String id;
  final String nurseryName;
  final String? contactPhone;
  final String? addressLine;
  final String? city;

  AdminNurserySummary toDomain() {
    return AdminNurserySummary(
      id: id,
      nurseryName: nurseryName,
      contactPhone: contactPhone,
      addressLine: addressLine,
      city: city,
    );
  }
}
