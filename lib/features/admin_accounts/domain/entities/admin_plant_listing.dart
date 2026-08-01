import 'package:green_warrior_app/features/admin_accounts/domain/entities/admin_nursery_summary.dart';

class AdminPlantListing {
  const AdminPlantListing({
    required this.id,
    required this.plantName,
    required this.category,
    required this.availableQuantity,
    this.specification,
    this.wholesalePriceAed,
    this.photoUrl,
    this.photoUrls = const <String>[],
    this.notes,
    this.approvalStatus = 'APPROVED',
    this.createdAt,
    this.updatedAt,
    this.nursery,
  });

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
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final AdminNurserySummary? nursery;
}
