import 'package:green_warrior_app/core/constants/environment_info.dart';
import 'package:green_warrior_app/features/home/data/dto/home_overview_dto.dart';

abstract interface class HomeLocalDataSource {
  Future<HomeOverviewDto> loadOverview();
}

final class EnvironmentHomeLocalDataSource implements HomeLocalDataSource {
  const EnvironmentHomeLocalDataSource({required this.environmentInfo});

  final EnvironmentInfo environmentInfo;

  @override
  Future<HomeOverviewDto> loadOverview() async {
    return HomeOverviewDto(
      headline: 'A scalable Flutter foundation',
      description:
          'Feature-first architecture with clean boundaries, Riverpod, GoRouter, and typed infrastructure.',
      environmentName: environmentInfo.name,
    );
  }
}
