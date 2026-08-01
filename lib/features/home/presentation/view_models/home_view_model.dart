import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:green_warrior_app/features/home/domain/use_cases/load_home_overview.dart';
import 'package:green_warrior_app/features/home/presentation/state/home_state.dart';
import 'package:green_warrior_app/features/home/presentation/view_models/home_dependencies.dart';

final homeViewModelProvider = NotifierProvider<HomeViewModel, HomeState>(
  HomeViewModel.new,
);

class HomeViewModel extends Notifier<HomeState> {
  @override
  HomeState build() {
    return const HomeState.initial();
  }

  Future<void> loadOverview() async {
    state = state.copyWith(status: HomeStatus.loading, clearFailure: true);

    final loadHomeOverview = LoadHomeOverview(ref.read(homeRepositoryProvider));
    final result = await loadHomeOverview();

    state = result.when(
      success: (overview) {
        return HomeState(status: HomeStatus.ready, overview: overview);
      },
      failure: (failure) {
        return state.copyWith(status: HomeStatus.failure, failure: failure);
      },
    );
  }
}
