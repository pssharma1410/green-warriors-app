import 'package:green_warrior_app/features/admin_accounts/domain/entities/admin_dashboard.dart';
import 'package:green_warrior_app/features/admin_accounts/domain/entities/admin_nursery_summary.dart';
import 'package:green_warrior_app/features/admin_accounts/domain/entities/admin_plant_listing.dart';
import 'package:green_warrior_app/features/admin_accounts/domain/entities/admin_stock_request.dart';
import 'package:green_warrior_app/features/admin_accounts/domain/entities/nursery_account_request.dart';

enum AdminAccountsStatus { initial, loading, ready, deciding, failure }

class AdminAccountsState {
  const AdminAccountsState({
    this.status = AdminAccountsStatus.initial,
    this.dashboard,
    this.requests = const <NurseryAccountRequest>[],
    this.plantInventory = const <AdminPlantListing>[],
    this.stockRequests = const <AdminStockRequest>[],
    this.nurseries = const <AdminNurserySummary>[],
    this.selectedNurseryInventory = const <AdminPlantListing>[],
    this.selectedNurseryId,
    this.approvalsLoaded = false,
    this.plantsLoaded = false,
    this.stockRequestsLoaded = false,
    this.nurseriesLoaded = false,
    this.errorMessage,
  });

  final AdminAccountsStatus status;
  final AdminDashboard? dashboard;
  final List<NurseryAccountRequest> requests;
  final List<AdminPlantListing> plantInventory;
  final List<AdminStockRequest> stockRequests;
  final List<AdminNurserySummary> nurseries;
  final List<AdminPlantListing> selectedNurseryInventory;
  final String? selectedNurseryId;
  final bool approvalsLoaded;
  final bool plantsLoaded;
  final bool stockRequestsLoaded;
  final bool nurseriesLoaded;
  final String? errorMessage;

  bool get isBusy =>
      status == AdminAccountsStatus.loading ||
      status == AdminAccountsStatus.deciding;

  AdminAccountsState copyWith({
    AdminAccountsStatus? status,
    AdminDashboard? dashboard,
    List<NurseryAccountRequest>? requests,
    List<AdminPlantListing>? plantInventory,
    List<AdminStockRequest>? stockRequests,
    List<AdminNurserySummary>? nurseries,
    List<AdminPlantListing>? selectedNurseryInventory,
    String? selectedNurseryId,
    bool? approvalsLoaded,
    bool? plantsLoaded,
    bool? stockRequestsLoaded,
    bool? nurseriesLoaded,
    bool clearSelectedNursery = false,
    String? errorMessage,
  }) {
    return AdminAccountsState(
      status: status ?? this.status,
      dashboard: dashboard ?? this.dashboard,
      requests: requests ?? this.requests,
      plantInventory: plantInventory ?? this.plantInventory,
      stockRequests: stockRequests ?? this.stockRequests,
      nurseries: nurseries ?? this.nurseries,
      selectedNurseryInventory:
          selectedNurseryInventory ?? this.selectedNurseryInventory,
      selectedNurseryId: clearSelectedNursery
          ? null
          : selectedNurseryId ?? this.selectedNurseryId,
      approvalsLoaded: approvalsLoaded ?? this.approvalsLoaded,
      plantsLoaded: plantsLoaded ?? this.plantsLoaded,
      stockRequestsLoaded: stockRequestsLoaded ?? this.stockRequestsLoaded,
      nurseriesLoaded: nurseriesLoaded ?? this.nurseriesLoaded,
      errorMessage: errorMessage,
    );
  }
}
