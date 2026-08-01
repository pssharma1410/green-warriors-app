import 'package:green_warrior_app/features/admin_accounts/domain/entities/admin_match_candidate.dart';

class AdminMatchCandidateDto {
  const AdminMatchCandidateDto({
    required this.listingId,
    required this.nurseryId,
    required this.nurseryName,
    required this.plantName,
    required this.category,
    required this.availableQuantity,
    this.specification,
    this.wholesalePriceAed,
    this.photoUrl,
  });

  factory AdminMatchCandidateDto.fromJsonWithBaseUrl(
    Map<String, Object?> json,
    Uri baseUrl,
  ) {
    return AdminMatchCandidateDto(
      listingId: json['listingId']! as String,
      nurseryId: json['nurseryId']! as String,
      nurseryName: json['nurseryName']! as String,
      plantName: json['plantName']! as String,
      category: json['category']! as String,
      specification: json['specification'] as String?,
      availableQuantity: json['availableQuantity']! as int,
      wholesalePriceAed: (json['wholesalePriceAed'] as num?)?.toDouble(),
      photoUrl: _absoluteUrl(json['photoUrl'] as String?, baseUrl),
    );
  }

  final String listingId;
  final String nurseryId;
  final String nurseryName;
  final String plantName;
  final String category;
  final String? specification;
  final int availableQuantity;
  final double? wholesalePriceAed;
  final String? photoUrl;

  AdminMatchCandidate toDomain() {
    return AdminMatchCandidate(
      listingId: listingId,
      nurseryId: nurseryId,
      nurseryName: nurseryName,
      plantName: plantName,
      category: category,
      specification: specification,
      availableQuantity: availableQuantity,
      wholesalePriceAed: wholesalePriceAed,
      photoUrl: photoUrl,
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
