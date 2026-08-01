import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:green_warrior_app/features/home/presentation/state/home_state.dart';
import 'package:green_warrior_app/features/home/presentation/view_models/home_dependencies.dart';
import 'package:green_warrior_app/features/home/presentation/view_models/home_view_model.dart';

import '../../../helpers/fake_home_repository.dart';

void main() {
  test('loads a ready overview from the repository', () async {
    final container = ProviderContainer(
      overrides: <Override>[
        homeRepositoryProvider.overrideWithValue(
          const SuccessfulHomeRepository(environmentName: 'unit'),
        ),
      ],
    );
    addTearDown(container.dispose);

    await container.read(homeViewModelProvider.notifier).loadOverview();

    final state = container.read(homeViewModelProvider);
    expect(state.status, HomeStatus.ready);
    expect(state.overview?.environmentName, 'unit');
  });

  test('reports failure without leaking raw exceptions', () async {
    final container = ProviderContainer(
      overrides: <Override>[
        homeRepositoryProvider.overrideWithValue(const FailingHomeRepository()),
      ],
    );
    addTearDown(container.dispose);

    await container.read(homeViewModelProvider.notifier).loadOverview();

    final state = container.read(homeViewModelProvider);
    expect(state.status, HomeStatus.failure);
    expect(state.failure?.message, 'Failed');
  });
}
