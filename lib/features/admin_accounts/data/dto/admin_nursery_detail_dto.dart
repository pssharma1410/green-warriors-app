import 'package:green_warrior_app/features/admin_accounts/data/dto/admin_plant_listing_dto.dart';
import 'package:green_warrior_app/features/admin_accounts/domain/entities/admin_nursery_detail.dart';

class AdminNurseryDetailDto {
  const AdminNurseryDetailDto({
    required this.id,
    required this.nurseryName,
    required this.inventory,
    this.contactPhone,
    this.addressLine,
    this.city,
    this.createdAt,
    this.updatedAt,
  });

  factory AdminNurseryDetailDto.fromJsonWithBaseUrl(
    Map<String, Object?> json,
    Uri baseUrl,
  ) {
    final inventoryValues = json['inventory'];
    return AdminNurseryDetailDto(
      id: json['id']! as String,
      nurseryName: json['nurseryName']! as String,
      contactPhone: json['contactPhone'] as String?,
      addressLine: json['addressLine'] as String?,
      city: json['city'] as String?,
      createdAt: json['createdAt'] as String?,
      updatedAt: json['updatedAt'] as String?,
      inventory: inventoryValues is List<Object?>
          ? inventoryValues
                .whereType<Map<String, Object?>>()
                .map(
                  (json) =>
                      AdminPlantListingDto.fromJsonWithBaseUrl(json, baseUrl),
                )
                .toList()
          : const <AdminPlantListingDto>[],
    );
  }

  final String id;
  final String nurseryName;
  final String? contactPhone;
  final String? addressLine;
  final String? city;
  final String? createdAt;
  final String? updatedAt;
  final List<AdminPlantListingDto> inventory;

  AdminNurseryDetail toDomain() {
    return AdminNurseryDetail(
      id: id,
      nurseryName: nurseryName,
      contactPhone: contactPhone,
      addressLine: addressLine,
      city: city,
      createdAt: createdAt == null ? null : DateTime.tryParse(createdAt!),
      updatedAt: updatedAt == null ? null : DateTime.tryParse(updatedAt!),
      inventory: inventory.map((dto) => dto.toDomain()).toList(),
    );
  }
}
