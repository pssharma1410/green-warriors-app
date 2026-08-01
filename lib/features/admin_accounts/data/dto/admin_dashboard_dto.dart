import 'package:green_warrior_app/features/admin_accounts/data/dto/admin_stock_request_dto.dart';
import 'package:green_warrior_app/features/admin_accounts/domain/entities/admin_dashboard.dart';

class AdminDashboardDto {
  const AdminDashboardDto({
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

  factory AdminDashboardDto.fromJsonWithBaseUrl(
    Map<String, Object?> json,
    Uri baseUrl,
  ) {
    final priorityRequestJson = _map(json['priorityRequest']);
    return AdminDashboardDto(
      openRequestCount: _int(json['openRequestCount']),
      matchingRequestCount: _int(json['matchingRequestCount']),
      inTransitRequestCount: _int(json['inTransitRequestCount']),
      completedTodayCount: _int(json['completedTodayCount']),
      approvalCount: _int(json['approvalCount']),
      pricesToSetCount: _int(json['pricesToSetCount']),
      verifiedNurseryCount: _int(json['verifiedNurseryCount']),
      totalNurseryCount: _int(json['totalNurseryCount']),
      recentlyUpdatedNurseryCount: _int(json['recentlyUpdatedNurseryCount']),
      activeDriverCount: _int(json['activeDriverCount']),
      priorityRequest: priorityRequestJson == null
          ? null
          : AdminStockRequestDto.fromJsonWithBaseUrl(
              priorityRequestJson,
              baseUrl,
            ),
    );
  }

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
  final AdminStockRequestDto? priorityRequest;

  AdminDashboard toDomain() {
    return AdminDashboard(
      openRequestCount: openRequestCount,
      matchingRequestCount: matchingRequestCount,
      inTransitRequestCount: inTransitRequestCount,
      completedTodayCount: completedTodayCount,
      approvalCount: approvalCount,
      pricesToSetCount: pricesToSetCount,
      verifiedNurseryCount: verifiedNurseryCount,
      totalNurseryCount: totalNurseryCount,
      recentlyUpdatedNurseryCount: recentlyUpdatedNurseryCount,
      activeDriverCount: activeDriverCount,
      priorityRequest: priorityRequest?.toDomain(),
    );
  }
}

Map<String, Object?>? _map(Object? value) {
  return value is Map<String, Object?> ? value : null;
}

int _int(Object? value) {
  return switch (value) {
    final int count => count,
    final num count => count.toInt(),
    _ => 0,
  };
}
