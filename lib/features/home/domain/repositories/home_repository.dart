import 'package:green_warrior_app/core/result/app_result.dart';
import 'package:green_warrior_app/features/home/domain/entities/home_overview.dart';

abstract interface class HomeRepository {
  Future<AppResult<HomeOverview>> loadOverview();
}
