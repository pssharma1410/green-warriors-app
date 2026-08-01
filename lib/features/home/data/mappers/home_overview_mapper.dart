import 'package:green_warrior_app/features/home/data/dto/home_overview_dto.dart';
import 'package:green_warrior_app/features/home/domain/entities/home_overview.dart';

extension HomeOverviewMapper on HomeOverviewDto {
  HomeOverview toDomain() {
    return HomeOverview(
      headline: headline,
      description: description,
      environmentName: environmentName,
    );
  }
}
