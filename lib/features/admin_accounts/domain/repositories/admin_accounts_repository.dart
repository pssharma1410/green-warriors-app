import 'package:green_warrior_app/core/result/app_result.dart';
import 'package:green_warrior_app/features/admin_accounts/domain/entities/admin_dashboard.dart';
import 'package:green_warrior_app/features/admin_accounts/domain/entities/admin_match_candidate.dart';
import 'package:green_warrior_app/features/admin_accounts/domain/entities/admin_nursery_detail.dart';
import 'package:green_warrior_app/features/admin_accounts/domain/entities/admin_nursery_summary.dart';
import 'package:green_warrior_app/features/admin_accounts/domain/entities/admin_plant_listing.dart';
import 'package:green_warrior_app/features/admin_accounts/domain/entities/admin_stock_match_line.dart';
import 'package:green_warrior_app/features/admin_accounts/domain/entities/admin_stock_request.dart';
import 'package:green_warrior_app/features/admin_accounts/domain/entities/admin_stock_request_match.dart';
import 'package:green_warrior_app/features/admin_accounts/domain/entities/nursery_account_request.dart';

abstract interface class AdminAccountsRepository {
  Future<AppResult<AdminDashboard>> loadDashboard();

  Future<AppResult<List<NurseryAccountRequest>>> loadPendingNurseries();

  Future<AppResult<List<AdminPlantListing>>> loadPlantInventory();

  Future<AppResult<AdminPlantListing>> loadPlantDetail(String plantId);

  Future<AppResult<AdminPlantListing>> approvePlantListing(String plantId);

  Future<AppResult<AdminPlantListing>> rejectPlantListing(String plantId);

  Future<AppResult<List<AdminStockRequest>>> loadStockRequests();

  Future<AppResult<AdminStockRequest>> loadStockRequestDetail(String requestId);

  Future<AppResult<List<AdminMatchCandidate>>> loadMatchCandidates(
    String requestId,
  );

  Future<AppResult<List<AdminStockRequestMatch>>> matchStockRequest(
    String requestId,
    List<AdminStockMatchLine> matches,
  );

  Future<AppResult<void>> dispatchStockRequest(String requestId);

  Future<AppResult<List<AdminNurserySummary>>> loadNurseries();

  Future<AppResult<AdminNurseryDetail>> loadNurseryDetail(String nurseryId);

  Future<AppResult<List<AdminPlantListing>>> loadNurseryInventory(
    String nurseryId,
  );

  Future<AppResult<NurseryAccountRequest>> approveNursery(String userId);

  Future<AppResult<NurseryAccountRequest>> rejectNursery(String userId);
}
