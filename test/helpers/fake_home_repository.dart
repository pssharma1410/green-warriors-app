import 'package:green_warrior_app/core/errors/app_failure.dart';
import 'package:green_warrior_app/core/result/app_result.dart';
import 'package:green_warrior_app/features/home/domain/entities/home_overview.dart';
import 'package:green_warrior_app/features/home/domain/repositories/home_repository.dart';

final class SuccessfulHomeRepository implements HomeRepository {
  const SuccessfulHomeRepository({this.environmentName = 'test'});

  final String environmentName;

  @override
  Future<AppResult<HomeOverview>> loadOverview() async {
    return AppSuccess<HomeOverview>(
      HomeOverview(
        headline: 'Headline',
        description: 'Description',
        environmentName: environmentName,
      ),
    );
  }
}

final class FailingHomeRepository implements HomeRepository {
  const FailingHomeRepository();

  @override
  Future<AppResult<HomeOverview>> loadOverview() async {
    return const AppFailureResult<HomeOverview>(
      UnexpectedFailure(message: 'Failed'),
    );
  }
}
