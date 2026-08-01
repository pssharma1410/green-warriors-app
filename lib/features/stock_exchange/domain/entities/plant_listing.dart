import 'package:green_warrior_app/features/stock_exchange/domain/entities/plant_category.dart';

class PlantListing {
  const PlantListing({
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
    this.approvalStatus = PlantListingApprovalStatus.approved,
  });

  final String id;
  final String plantName;
  final String? commonNameAr;
  final PlantCategory category;
  final String? specification;
  final int availableQuantity;
  final double? wholesalePriceAed;
  final String? photoUrl;
  final List<String> photoUrls;
  final String? notes;
  final PlantListingApprovalStatus approvalStatus;
}

enum PlantListingApprovalStatus {
  pendingApproval,
  approved,
  rejected,
  unknown;

  static PlantListingApprovalStatus parse(String? value) {
    final normalized = value
        ?.trim()
        .replaceAll('-', '_')
        .replaceAll(' ', '_')
        .toUpperCase();
    return switch (normalized) {
      'PENDING_APPROVAL' || 'PENDING' => pendingApproval,
      'APPROVED' || 'ACTIVE' => approved,
      'REJECTED' => rejected,
      _ => unknown,
    };
  }

  String get label {
    return switch (this) {
      PlantListingApprovalStatus.pendingApproval => 'Pending approval',
      PlantListingApprovalStatus.approved => 'Active',
      PlantListingApprovalStatus.rejected => 'Rejected',
      PlantListingApprovalStatus.unknown => 'Review',
    };
  }
}
