import 'package:green_warrior_app/features/admin_accounts/domain/entities/admin_nursery_summary.dart';

class AdminStockRequestMatch {
  const AdminStockRequestMatch({
    required this.id,
    required this.listingId,
    required this.supplierNursery,
    required this.quantity,
  });

  final String id;
  final String listingId;
  final AdminNurserySummary supplierNursery;
  final int quantity;
}
