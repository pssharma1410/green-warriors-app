import 'package:green_warrior_app/features/stock_exchange/domain/entities/plant_listing.dart';
import 'package:green_warrior_app/features/stock_exchange/domain/entities/plant_category.dart';

class PlantListingDto {
  const PlantListingDto({
    required this.id,
    required this.plantName,
    required this.category,
    required this.availableQuantity,
    this.commonNameAr,
    this.specification,
    this.wholesalePriceAed,
    this.photoUrl,
    this.photoUrls = const <String>[],
    this.notes,
    this.approvalStatus,
  });

  factory PlantListingDto.fromJson(Map<String, Object?> json) {
    return PlantListingDto(
      id: json['id'] as String,
      plantName: json['plantName'] as String,
      commonNameAr: json['commonNameAr'] as String?,
      category: json['category'] as String,
      specification: json['specification'] as String?,
      availableQuantity: json['availableQuantity'] as int,
      wholesalePriceAed: (json['wholesalePriceAed'] as num?)?.toDouble(),
      photoUrl: json['photoUrl'] as String?,
      photoUrls: _stringList(json['photoUrls']),
      notes: json['notes'] as String?,
      approvalStatus: json['approvalStatus'] as String?,
    );
  }

  factory PlantListingDto.fromJsonWithBaseUrl(
    Map<String, Object?> json,
    Uri baseUrl,
  ) {
    final dto = PlantListingDto.fromJson(json);
    return PlantListingDto(
      id: dto.id,
      plantName: dto.plantName,
      commonNameAr: dto.commonNameAr,
      category: dto.category,
      specification: dto.specification,
      availableQuantity: dto.availableQuantity,
      wholesalePriceAed: dto.wholesalePriceAed,
      photoUrl: _absoluteUrl(dto.photoUrl, baseUrl),
      photoUrls: dto.photoUrls
          .map((value) => _absoluteUrl(value, baseUrl))
          .whereType<String>()
          .toList(),
      notes: dto.notes,
      approvalStatus: dto.approvalStatus,
    );
  }

  final String id;
  final String plantName;
  final String? commonNameAr;
  final String category;
  final String? specification;
  final int availableQuantity;
  final double? wholesalePriceAed;
  final String? photoUrl;
  final List<String> photoUrls;
  final String? notes;
  final String? approvalStatus;

  PlantListing toDomain() {
    return PlantListing(
      id: id,
      plantName: plantName,
      commonNameAr: commonNameAr,
      category: PlantCategory.parse(category),
      specification: specification,
      availableQuantity: availableQuantity,
      wholesalePriceAed: wholesalePriceAed,
      photoUrl: photoUrl,
      photoUrls: photoUrls,
      notes: notes,
      approvalStatus: PlantListingApprovalStatus.parse(approvalStatus),
    );
  }
}

List<String> _stringList(Object? value) {
  if (value is! List<Object?>) {
    return const <String>[];
  }
  return value.whereType<String>().toList();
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
