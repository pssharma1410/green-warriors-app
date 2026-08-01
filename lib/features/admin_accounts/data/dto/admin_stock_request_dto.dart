import 'package:green_warrior_app/features/admin_accounts/data/dto/admin_nursery_summary_dto.dart';
import 'package:green_warrior_app/features/admin_accounts/domain/entities/admin_stock_request.dart';

class AdminStockRequestDto {
  const AdminStockRequestDto({
    required this.id,
    required this.plantName,
    required this.category,
    required this.quantity,
    required this.status,
    required this.matchedQuantity,
    this.specification,
    this.requiredBy,
    this.deliveryNote,
    this.notes,
    this.referencePhotoUrl,
    this.createdAt,
    this.requestingNursery,
  });

  factory AdminStockRequestDto.fromJsonWithBaseUrl(
    Map<String, Object?> json,
    Uri baseUrl,
  ) {
    final requestingNursery = json['requestingNursery'];
    return AdminStockRequestDto(
      id: json['id']! as String,
      plantName: json['plantName']! as String,
      category: json['category']! as String,
      specification: json['specification'] as String?,
      quantity: json['quantity']! as int,
      requiredBy: json['requiredBy'] as String?,
      deliveryNote: json['deliveryNote'] as String?,
      notes: json['notes'] as String?,
      referencePhotoUrl: _absoluteUrl(
        json['referencePhotoUrl'] as String?,
        baseUrl,
      ),
      status: json['status']! as String,
      matchedQuantity: json['matchedQuantity'] as int? ?? 0,
      createdAt: json['createdAt'] as String?,
      requestingNursery: requestingNursery is Map<String, Object?>
          ? AdminNurserySummaryDto.fromJson(requestingNursery)
          : null,
    );
  }

  final String id;
  final String plantName;
  final String category;
  final String? specification;
  final int quantity;
  final String? requiredBy;
  final String? deliveryNote;
  final String? notes;
  final String? referencePhotoUrl;
  final String status;
  final int matchedQuantity;
  final String? createdAt;
  final AdminNurserySummaryDto? requestingNursery;

  AdminStockRequest toDomain() {
    return AdminStockRequest(
      id: id,
      plantName: plantName,
      category: category,
      specification: specification,
      quantity: quantity,
      requiredBy: requiredBy == null ? null : DateTime.tryParse(requiredBy!),
      deliveryNote: deliveryNote,
      notes: notes,
      referencePhotoUrl: referencePhotoUrl,
      status: status,
      matchedQuantity: matchedQuantity,
      createdAt: createdAt == null ? null : DateTime.tryParse(createdAt!),
      requestingNursery: requestingNursery?.toDomain(),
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
