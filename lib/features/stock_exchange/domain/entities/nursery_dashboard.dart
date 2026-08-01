import 'package:green_warrior_app/features/stock_exchange/domain/entities/stock_request.dart';
import 'package:green_warrior_app/features/stock_exchange/domain/entities/plant_category.dart';

class NurseryDashboard {
  const NurseryDashboard({
    required this.nurseryName,
    required this.openRequestCount,
    required this.inTransitRequestCount,
    required this.recentActivity,
  });

  final String nurseryName;
  final int openRequestCount;
  final int inTransitRequestCount;
  final List<NurseryDashboardActivity> recentActivity;

  NurseryDashboard copyWith({
    int? openRequestCount,
    int? inTransitRequestCount,
    List<NurseryDashboardActivity>? recentActivity,
  }) {
    return NurseryDashboard(
      nurseryName: nurseryName,
      openRequestCount: openRequestCount ?? this.openRequestCount,
      inTransitRequestCount:
          inTransitRequestCount ?? this.inTransitRequestCount,
      recentActivity: recentActivity ?? this.recentActivity,
    );
  }
}

class NurseryDashboardActivity {
  const NurseryDashboardActivity({
    required this.id,
    required this.plantName,
    required this.category,
    required this.status,
    this.specification,
  });

  final String id;
  final String plantName;
  final PlantCategory category;
  final String? specification;
  final StockRequestStatus status;
}
