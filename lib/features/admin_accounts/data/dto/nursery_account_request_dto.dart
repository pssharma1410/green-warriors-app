import 'package:green_warrior_app/features/admin_accounts/domain/entities/nursery_account_request.dart';

class NurseryAccountRequestDto {
  const NurseryAccountRequestDto({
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

  factory NurseryAccountRequestDto.fromJson(Map<String, Object?> json) {
    return NurseryAccountRequestDto(
      userId: json['userId'] as String,
      nurseryId: json['nurseryId'] as String?,
      email: json['email'] as String,
      status: json['status'] as String,
      nurseryName: json['nurseryName'] as String? ?? 'Nursery account',
      contactPhone: json['contactPhone'] as String?,
      addressLine: json['addressLine'] as String?,
      city: json['city'] as String?,
      createdAt: json['createdAt'] as String?,
    );
  }

  final String userId;
  final String? nurseryId;
  final String email;
  final String status;
  final String nurseryName;
  final String? contactPhone;
  final String? addressLine;
  final String? city;
  final String? createdAt;

  NurseryAccountRequest toDomain() {
    return NurseryAccountRequest(
      userId: userId,
      nurseryId: nurseryId,
      email: email,
      status: status,
      nurseryName: nurseryName,
      contactPhone: contactPhone,
      addressLine: addressLine,
      city: city,
      createdAt: createdAt == null ? null : DateTime.tryParse(createdAt!),
    );
  }
}
