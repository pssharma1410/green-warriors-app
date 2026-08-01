import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:green_warrior_app/core/result/app_result.dart';
import 'package:green_warrior_app/features/admin_accounts/domain/entities/admin_dashboard.dart';
import 'package:green_warrior_app/features/admin_accounts/domain/entities/admin_plant_listing.dart';
import 'package:green_warrior_app/features/admin_accounts/domain/entities/nursery_account_request.dart';
import 'package:green_warrior_app/features/admin_accounts/presentation/state/admin_accounts_state.dart';
import 'package:green_warrior_app/features/admin_accounts/presentation/view_models/admin_accounts_dependencies.dart';

final adminAccountsViewModelProvider =
    NotifierProvider<AdminAccountsViewModel, AdminAccountsState>(
      AdminAccountsViewModel.new,
    );

class AdminAccountsViewModel extends Notifier<AdminAccountsState> {
  @override
  AdminAccountsState build() => const AdminAccountsState();

  Future<void> load() async {
    state = state.copyWith(status: AdminAccountsStatus.loading);
    final repository = ref.read(adminAccountsRepositoryProvider);
    final dashboardResult = await repository.loadDashboard();

    if (dashboardResult is AppFailureResult<AdminDashboard>) {
      state = state.copyWith(
        status: AdminAccountsStatus.failure,
        errorMessage: dashboardResult.failure.message,
      );
      return;
    }

    state = state.copyWith(
      status: AdminAccountsStatus.ready,
      dashboard: (dashboardResult as AppSuccess<AdminDashboard>).value,
      clearSelectedNursery: true,
    );
  }

  Future<void> loadApprovals({bool force = false}) async {
    if (state.approvalsLoaded && !force) {
      return;
    }
    state = state.copyWith(status: AdminAccountsStatus.deciding);
    final result = await ref
        .read(adminAccountsRepositoryProvider)
        .loadPendingNurseries();
    state = result.when(
      success: (requests) => state.copyWith(
        status: AdminAccountsStatus.ready,
        requests: requests,
        approvalsLoaded: true,
      ),
      failure: (failure) => state.copyWith(
        status: AdminAccountsStatus.ready,
        errorMessage: failure.message,
      ),
    );
  }

  Future<void> loadPlants({bool force = false}) async {
    if (state.plantsLoaded && !force) {
      return;
    }
    state = state.copyWith(status: AdminAccountsStatus.deciding);
    final result = await ref
        .read(adminAccountsRepositoryProvider)
        .loadPlantInventory();
    state = result.when(
      success: (inventory) => state.copyWith(
        status: AdminAccountsStatus.ready,
        plantInventory: inventory,
        plantsLoaded: true,
      ),
      failure: (failure) => state.copyWith(
        status: AdminAccountsStatus.ready,
        errorMessage: failure.message,
      ),
    );
  }

  Future<void> loadNurseries({bool force = false}) async {
    if (state.nurseriesLoaded && !force) {
      return;
    }
    state = state.copyWith(status: AdminAccountsStatus.deciding);
    final result = await ref
        .read(adminAccountsRepositoryProvider)
        .loadNurseries();
    state = result.when(
      success: (nurseries) => state.copyWith(
        status: AdminAccountsStatus.ready,
        nurseries: nurseries,
        nurseriesLoaded: true,
      ),
      failure: (failure) => state.copyWith(
        status: AdminAccountsStatus.ready,
        errorMessage: failure.message,
      ),
    );
  }

  Future<void> loadStockRequests({bool force = false}) async {
    if (state.stockRequestsLoaded && !force) {
      return;
    }
    state = state.copyWith(status: AdminAccountsStatus.deciding);
    final result = await ref
        .read(adminAccountsRepositoryProvider)
        .loadStockRequests();
    state = result.when(
      success: (requests) => state.copyWith(
        status: AdminAccountsStatus.ready,
        stockRequests: requests,
        stockRequestsLoaded: true,
      ),
      failure: (failure) => state.copyWith(
        status: AdminAccountsStatus.ready,
        errorMessage: failure.message,
      ),
    );
  }

  Future<void> loadNurseryInventory(String nurseryId) async {
    state = state.copyWith(
      status: AdminAccountsStatus.deciding,
      selectedNurseryId: nurseryId,
    );
    final result = await ref
        .read(adminAccountsRepositoryProvider)
        .loadNurseryInventory(nurseryId);
    state = result.when(
      success: (inventory) => state.copyWith(
        status: AdminAccountsStatus.ready,
        selectedNurseryInventory: inventory,
        selectedNurseryId: nurseryId,
      ),
      failure: (failure) => state.copyWith(
        status: AdminAccountsStatus.ready,
        errorMessage: failure.message,
      ),
    );
  }

  Future<bool> approve(String userId) {
    return _decide(userId, approve: true);
  }

  Future<bool> reject(String userId) {
    return _decide(userId, approve: false);
  }

  Future<bool> approveListing(String listingId) {
    return _decideListing(listingId, approve: true);
  }

  Future<bool> rejectListing(String listingId) {
    return _decideListing(listingId, approve: false);
  }

  Future<bool> _decideListing(String listingId, {required bool approve}) async {
    state = state.copyWith(status: AdminAccountsStatus.deciding);
    final repository = ref.read(adminAccountsRepositoryProvider);
    final AppResult<AdminPlantListing> result = approve
        ? await repository.approvePlantListing(listingId)
        : await repository.rejectPlantListing(listingId);

    return result.when(
      success: (listing) {
        final dashboard = state.dashboard;
        state = state.copyWith(
          status: AdminAccountsStatus.ready,
          dashboard: approve
              ? dashboard?.copyWith(
                  approvalCount: dashboard.approvalCount > 0
                      ? dashboard.approvalCount - 1
                      : 0,
                )
              : dashboard,
          plantInventory: state.plantInventory
              .map((item) => item.id == listing.id ? listing : item)
              .toList(),
          selectedNurseryInventory: state.selectedNurseryInventory
              .map((item) => item.id == listing.id ? listing : item)
              .toList(),
        );
        return true;
      },
      failure: (failure) {
        state = state.copyWith(
          status: AdminAccountsStatus.ready,
          errorMessage: failure.message,
        );
        return false;
      },
    );
  }

  Future<bool> _decide(String userId, {required bool approve}) async {
    state = state.copyWith(status: AdminAccountsStatus.deciding);
    final repository = ref.read(adminAccountsRepositoryProvider);
    final AppResult<NurseryAccountRequest> result = approve
        ? await repository.approveNursery(userId)
        : await repository.rejectNursery(userId);

    return result.when(
      success: (_) {
        final dashboard = state.dashboard;
        state = state.copyWith(
          status: AdminAccountsStatus.ready,
          dashboard: dashboard?.copyWith(
            approvalCount: dashboard.approvalCount > 0
                ? dashboard.approvalCount - 1
                : 0,
          ),
          requests: state.requests
              .where((request) => request.userId != userId)
              .toList(),
        );
        return true;
      },
      failure: (failure) {
        state = state.copyWith(
          status: AdminAccountsStatus.ready,
          errorMessage: failure.message,
        );
        return false;
      },
    );
  }
}
