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
}
