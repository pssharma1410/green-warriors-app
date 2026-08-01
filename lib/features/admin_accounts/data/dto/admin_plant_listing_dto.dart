import 'package:green_warrior_app/features/admin_accounts/data/dto/admin_nursery_summary_dto.dart';
import 'package:green_warrior_app/features/admin_accounts/domain/entities/admin_plant_listing.dart';

class AdminPlantListingDto {
  const AdminPlantListingDto({
    required this.id,
    required this.plantName,
    required this.category,
    required this.availableQuantity,
    required this.photoUrls,
    this.specification,
    this.wholesalePriceAed,
    this.photoUrl,
    this.notes,
    this.approvalStatus = 'APPROVED',
    this.createdAt,
    this.updatedAt,
    this.nursery,
  });

  factory AdminPlantListingDto.fromJsonWithBaseUrl(
    Map<String, Object?> json,
    Uri baseUrl,
  ) {
    final nursery = _jsonMap(json['nursery']);
    final photoValues = json['photoUrls'];
    return AdminPlantListingDto(
      id: json['id']! as String,
      plantName: json['plantName']! as String,
      category: json['category']! as String,
      specification: json['specification'] as String?,
      availableQuantity: json['availableQuantity']! as int,
      wholesalePriceAed: (json['wholesalePriceAed'] as num?)?.toDouble(),
      photoUrl: _absoluteUrl(json['photoUrl'] as String?, baseUrl),
      photoUrls: photoValues is List<Object?>
          ? photoValues
                .whereType<String>()
                .map((value) => _absoluteUrl(value, baseUrl))
                .whereType<String>()
                .toList()
          : const <String>[],
      notes: json['notes'] as String?,
      approvalStatus: json['approvalStatus'] as String? ?? 'APPROVED',
      createdAt: json['createdAt'] as String?,
      updatedAt: json['updatedAt'] as String?,
      nursery: nursery == null
          ? null
          : AdminNurserySummaryDto.fromJson(nursery),
    );
  }

  final String id;
  final String plantName;
  final String category;
  final String? specification;
  final int availableQuantity;
  final double? wholesalePriceAed;
  final String? photoUrl;
  final List<String> photoUrls;
  final String? notes;
  final String approvalStatus;
  final String? createdAt;
  final String? updatedAt;
  final AdminNurserySummaryDto? nursery;

  AdminPlantListing toDomain() {
    return AdminPlantListing(
      id: id,
      plantName: plantName,
      category: category,
      specification: specification,
      availableQuantity: availableQuantity,
      wholesalePriceAed: wholesalePriceAed,
      photoUrl: photoUrl,
      photoUrls: photoUrls,
      notes: notes,
      approvalStatus: approvalStatus,
      createdAt: createdAt == null ? null : DateTime.tryParse(createdAt!),
      updatedAt: updatedAt == null ? null : DateTime.tryParse(updatedAt!),
      nursery: nursery?.toDomain(),
    );
  }
}

String? _absoluteUrl(String? value, Uri baseUrl) {
  if (value == null || value.isEmpty) {
    return null;
  }
  final uri = Uri.tryParse(value);
  if (uri != null && uri.hasScheme) {
    return value;
  }
  return baseUrl.replace(path: value).toString();
}

Map<String, Object?>? _jsonMap(Object? value) {
  if (value is! Map) {
    return null;
  }
  return value.map<String, Object?>(
    (key, value) => MapEntry(key.toString(), value),
  );
}
