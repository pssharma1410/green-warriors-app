import 'package:green_warrior_app/core/errors/app_failure.dart';
import 'package:green_warrior_app/core/result/app_result.dart';
import 'package:green_warrior_app/features/home/data/datasources/home_local_data_source.dart';
import 'package:green_warrior_app/features/home/data/mappers/home_overview_mapper.dart';
import 'package:green_warrior_app/features/home/domain/entities/home_overview.dart';
import 'package:green_warrior_app/features/home/domain/repositories/home_repository.dart';

final class DefaultHomeRepository implements HomeRepository {
  const DefaultHomeRepository({required HomeLocalDataSource localDataSource})
    : _localDataSource = localDataSource;

  final HomeLocalDataSource _localDataSource;

  @override
  Future<AppResult<HomeOverview>> loadOverview() async {
    try {
      final dto = await _localDataSource.loadOverview();
      return AppSuccess<HomeOverview>(dto.toDomain());
    } on Object catch (error) {
      return AppFailureResult<HomeOverview>(
        UnexpectedFailure(
          message: 'Unable to load the home overview.',
          cause: error,
        ),
      );
    }
  }
}
