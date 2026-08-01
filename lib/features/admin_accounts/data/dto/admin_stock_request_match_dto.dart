import 'package:green_warrior_app/features/admin_accounts/data/dto/admin_nursery_summary_dto.dart';
import 'package:green_warrior_app/features/admin_accounts/domain/entities/admin_stock_request_match.dart';

class AdminStockRequestMatchDto {
  const AdminStockRequestMatchDto({
    required this.id,
    required this.listingId,
    required this.supplierNursery,
    required this.quantity,
  });

  factory AdminStockRequestMatchDto.fromJson(Map<String, Object?> json) {
    return AdminStockRequestMatchDto(
      id: json['id']! as String,
      listingId: json['listingId']! as String,
      supplierNursery: AdminNurserySummaryDto.fromJson(
        json['supplierNursery']! as Map<String, Object?>,
      ),
      quantity: json['quantity']! as int,
    );
  }

  final String id;
  final String listingId;
  final AdminNurserySummaryDto supplierNursery;
  final int quantity;

  AdminStockRequestMatch toDomain() {
    return AdminStockRequestMatch(
      id: id,
      listingId: listingId,
      supplierNursery: supplierNursery.toDomain(),
      quantity: quantity,
    );
  }
}
