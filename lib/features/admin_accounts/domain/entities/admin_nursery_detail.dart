import 'package:green_warrior_app/features/admin_accounts/domain/entities/admin_plant_listing.dart';

class AdminNurseryDetail {
  const AdminNurseryDetail({
    required this.id,
    required this.nurseryName,
    required this.inventory,
    this.contactPhone,
    this.addressLine,
    this.city,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String nurseryName;
  final String? contactPhone;
  final String? addressLine;
  final String? city;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final List<AdminPlantListing> inventory;
}
