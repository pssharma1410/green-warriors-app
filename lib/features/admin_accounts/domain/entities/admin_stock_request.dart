import 'package:green_warrior_app/features/admin_accounts/domain/entities/admin_nursery_summary.dart';

class AdminStockRequest {
  const AdminStockRequest({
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

  final String id;
  final String plantName;
  final String category;
  final String? specification;
  final int quantity;
  final DateTime? requiredBy;
  final String? deliveryNote;
  final String? notes;
  final String? referencePhotoUrl;
  final String status;
  final int matchedQuantity;
  final DateTime? createdAt;
  final AdminNurserySummary? requestingNursery;

  AdminStockRequest copyWith({
    String? id,
    String? plantName,
    String? category,
    String? specification,
    int? quantity,
    DateTime? requiredBy,
    String? deliveryNote,
    String? notes,
    String? referencePhotoUrl,
    String? status,
    int? matchedQuantity,
    DateTime? createdAt,
    AdminNurserySummary? requestingNursery,
  }) {
    return AdminStockRequest(
      id: id ?? this.id,
      plantName: plantName ?? this.plantName,
      category: category ?? this.category,
      specification: specification ?? this.specification,
      quantity: quantity ?? this.quantity,
      requiredBy: requiredBy ?? this.requiredBy,
      deliveryNote: deliveryNote ?? this.deliveryNote,
      notes: notes ?? this.notes,
      referencePhotoUrl: referencePhotoUrl ?? this.referencePhotoUrl,
      status: status ?? this.status,
      matchedQuantity: matchedQuantity ?? this.matchedQuantity,
      createdAt: createdAt ?? this.createdAt,
      requestingNursery: requestingNursery ?? this.requestingNursery,
    );
  }
}
