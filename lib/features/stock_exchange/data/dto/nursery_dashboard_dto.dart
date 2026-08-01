import 'package:green_warrior_app/features/stock_exchange/domain/entities/nursery_dashboard.dart';
import 'package:green_warrior_app/features/stock_exchange/domain/entities/plant_category.dart';
import 'package:green_warrior_app/features/stock_exchange/domain/entities/stock_request.dart';

class NurseryDashboardDto {
  const NurseryDashboardDto({
    required this.nurseryName,
    required this.openRequestCount,
    required this.inTransitRequestCount,
    required this.recentActivity,
  });

  factory NurseryDashboardDto.fromJson(Map<String, Object?> json) {
    return NurseryDashboardDto(
      nurseryName: json['nurseryName']! as String,
      openRequestCount: json['openRequestCount']! as int,
      inTransitRequestCount: json['inTransitRequestCount']! as int,
      recentActivity: _maps(
        json['recentActivity'],
      ).map(NurseryDashboardActivityDto.fromJson).toList(),
    );
  }

  final String nurseryName;
  final int openRequestCount;
  final int inTransitRequestCount;
  final List<NurseryDashboardActivityDto> recentActivity;

  NurseryDashboard toDomain() {
    return NurseryDashboard(
      nurseryName: nurseryName,
      openRequestCount: openRequestCount,
      inTransitRequestCount: inTransitRequestCount,
      recentActivity: recentActivity
          .map((activity) => activity.toDomain())
          .toList(),
    );
  }
}

class NurseryDashboardActivityDto {
  const NurseryDashboardActivityDto({
    required this.id,
    required this.plantName,
    required this.category,
    required this.status,
    this.specification,
  });

  factory NurseryDashboardActivityDto.fromJson(Map<String, Object?> json) {
    return NurseryDashboardActivityDto(
      id: json['id']! as String,
      plantName: json['plantName']! as String,
      category: json['category']! as String,
      specification: json['specification'] as String?,
      status: json['status']! as String,
    );
  }

  final String id;
  final String plantName;
  final String category;
  final String? specification;
  final String status;

  NurseryDashboardActivity toDomain() {
    return NurseryDashboardActivity(
      id: id,
      plantName: plantName,
      category: PlantCategory.parse(category),
      specification: specification,
      status: StockRequestStatus.parse(status),
    );
  }
}

List<Map<String, Object?>> _maps(Object? value) {
  if (value is! List<Object?>) {
    return const <Map<String, Object?>>[];
  }
  return value.whereType<Map<String, Object?>>().toList();
}
