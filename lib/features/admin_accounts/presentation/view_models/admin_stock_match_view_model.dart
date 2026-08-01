import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:green_warrior_app/core/result/app_result.dart';
import 'package:green_warrior_app/features/admin_accounts/domain/entities/admin_stock_request.dart';
import 'package:green_warrior_app/features/admin_accounts/presentation/state/admin_stock_match_state.dart';
import 'package:green_warrior_app/features/admin_accounts/presentation/view_models/admin_accounts_dependencies.dart';

final adminStockMatchViewModelProvider = NotifierProvider.autoDispose
    .family<AdminStockMatchViewModel, AdminStockMatchState, String>(
      AdminStockMatchViewModel.new,
    );

class AdminStockMatchViewModel extends Notifier<AdminStockMatchState> {
  AdminStockMatchViewModel(this.requestId);

  final String requestId;

  @override
  AdminStockMatchState build() => const AdminStockMatchState();

  Future<void> load() async {
    state = state.copyWith(status: AdminStockMatchStatus.loading);
    final repository = ref.read(adminAccountsRepositoryProvider);
    final requestResult = await repository.loadStockRequestDetail(requestId);
    if (requestResult is AppFailureResult<AdminStockRequest>) {
      state = state.copyWith(
        status: AdminStockMatchStatus.failure,
        errorMessage: requestResult.failure.message,
      );
      return;
    }

    state = state.copyWith(
      status: AdminStockMatchStatus.ready,
      request: (requestResult as AppSuccess<AdminStockRequest>).value,
    );
  }

  Future<bool> dispatch() async {
    state = state.copyWith(status: AdminStockMatchStatus.submitting);
    final result = await ref
        .read(adminAccountsRepositoryProvider)
        .dispatchStockRequest(requestId);
    if (result is AppFailureResult<void>) {
      state = state.copyWith(
        status: AdminStockMatchStatus.ready,
        errorMessage: result.failure.message,
      );
      return false;
    }
    await load();
    return true;
  }
}
