import 'package:green_warrior_app/features/admin_accounts/domain/entities/admin_stock_request.dart';
import 'package:green_warrior_app/features/admin_accounts/domain/entities/admin_stock_request_match.dart';

enum AdminStockMatchStatus { initial, loading, ready, submitting, failure }

class AdminStockMatchState {
  const AdminStockMatchState({
    this.status = AdminStockMatchStatus.initial,
    this.request,
    this.matches = const <AdminStockRequestMatch>[],
    this.errorMessage,
  });

  final AdminStockMatchStatus status;
  final AdminStockRequest? request;
  final List<AdminStockRequestMatch> matches;
  final String? errorMessage;

  bool get isBusy =>
      status == AdminStockMatchStatus.loading ||
      status == AdminStockMatchStatus.submitting;

  int get remainingQuantity {
    final stockRequest = request;
    if (stockRequest == null) {
      return 0;
    }
    final remaining = stockRequest.quantity - stockRequest.matchedQuantity;
    return remaining < 0 ? 0 : remaining;
  }

  AdminStockMatchState copyWith({
    AdminStockMatchStatus? status,
    AdminStockRequest? request,
    List<AdminStockRequestMatch>? matches,
    String? errorMessage,
  }) {
    return AdminStockMatchState(
      status: status ?? this.status,
      request: request ?? this.request,
      matches: matches ?? this.matches,
      errorMessage: errorMessage,
    );
  }
}
