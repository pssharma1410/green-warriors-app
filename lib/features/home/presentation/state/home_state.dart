import 'package:green_warrior_app/core/errors/app_failure.dart';
import 'package:green_warrior_app/features/home/domain/entities/home_overview.dart';

enum HomeStatus { initial, loading, ready, failure }

class HomeState {
  const HomeState({required this.status, this.overview, this.failure});

  const HomeState.initial()
    : status = HomeStatus.initial,
      overview = null,
      failure = null;

  final HomeStatus status;
  final HomeOverview? overview;
  final AppFailure? failure;

  HomeState copyWith({
    HomeStatus? status,
    HomeOverview? overview,
    AppFailure? failure,
    bool clearFailure = false,
  }) {
    return HomeState(
      status: status ?? this.status,
      overview: overview ?? this.overview,
      failure: clearFailure ? null : failure ?? this.failure,
    );
  }
}
