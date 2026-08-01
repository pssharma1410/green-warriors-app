import 'package:green_warrior_app/core/result/app_result.dart';
import 'package:green_warrior_app/features/home/domain/entities/home_overview.dart';
import 'package:green_warrior_app/features/home/domain/repositories/home_repository.dart';

final class LoadHomeOverview {
  const LoadHomeOverview(this._repository);

  final HomeRepository _repository;

  Future<AppResult<HomeOverview>> call() {
    return _repository.loadOverview();
  }
}
