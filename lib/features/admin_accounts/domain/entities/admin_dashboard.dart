import 'package:green_warrior_app/features/admin_accounts/domain/entities/admin_stock_request.dart';

class AdminDashboard {
  const AdminDashboard({
    required this.openRequestCount,
    required this.matchingRequestCount,
    required this.inTransitRequestCount,
    required this.completedTodayCount,
    required this.approvalCount,
    required this.pricesToSetCount,
    required this.verifiedNurseryCount,
    required this.totalNurseryCount,
    required this.recentlyUpdatedNurseryCount,
    required this.activeDriverCount,
    required this.priorityRequest,
  });

  final int openRequestCount;
  final int matchingRequestCount;
  final int inTransitRequestCount;
  final int completedTodayCount;
  final int approvalCount;
  final int pricesToSetCount;
  final int verifiedNurseryCount;
  final int totalNurseryCount;
  final int recentlyUpdatedNurseryCount;
  final int activeDriverCount;
  final AdminStockRequest? priorityRequest;

  AdminDashboard copyWith({
    int? openRequestCount,
    int? matchingRequestCount,
    int? inTransitRequestCount,
    int? completedTodayCount,
    int? approvalCount,
    int? pricesToSetCount,
    int? verifiedNurseryCount,
    int? totalNurseryCount,
    int? recentlyUpdatedNurseryCount,
    int? activeDriverCount,
    AdminStockRequest? priorityRequest,
    bool clearPriorityRequest = false,
  }) {
    return AdminDashboard(
      openRequestCount: openRequestCount ?? this.openRequestCount,
      matchingRequestCount: matchingRequestCount ?? this.matchingRequestCount,
      inTransitRequestCount:
          inTransitRequestCount ?? this.inTransitRequestCount,
      completedTodayCount: completedTodayCount ?? this.completedTodayCount,
      approvalCount: approvalCount ?? this.approvalCount,
      pricesToSetCount: pricesToSetCount ?? this.pricesToSetCount,
      verifiedNurseryCount: verifiedNurseryCount ?? this.verifiedNurseryCount,
      totalNurseryCount: totalNurseryCount ?? this.totalNurseryCount,
      recentlyUpdatedNurseryCount:
          recentlyUpdatedNurseryCount ?? this.recentlyUpdatedNurseryCount,
      activeDriverCount: activeDriverCount ?? this.activeDriverCount,
      priorityRequest: clearPriorityRequest
          ? null
          : priorityRequest ?? this.priorityRequest,
    );
  }
}
