import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:green_warrior_app/app/localization/generated/app_localizations.dart';
import 'package:green_warrior_app/app/theme/app_spacing.dart';
import 'package:green_warrior_app/core/widgets/app_content_frame.dart';
import 'package:green_warrior_app/core/widgets/app_error_state.dart';
import 'package:green_warrior_app/core/widgets/app_loading_state.dart';
import 'package:green_warrior_app/features/home/presentation/state/home_state.dart';
import 'package:green_warrior_app/features/home/presentation/view_models/home_view_model.dart';
import 'package:green_warrior_app/features/home/presentation/widgets/environment_badge.dart';
import 'package:green_warrior_app/features/home/presentation/widgets/home_overview_panel.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  @override
  void initState() {
    super.initState();
    Future<void>.microtask(() {
      ref.read(homeViewModelProvider.notifier).loadOverview();
    });
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final state = ref.watch(homeViewModelProvider);

    return Scaffold(
      appBar: AppBar(title: Text(localizations.homeTitle)),
      body: SafeArea(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 180),
          child: switch (state.status) {
            HomeStatus.initial || HomeStatus.loading => AppLoadingState(
              key: const ValueKey<String>('home-loading'),
              label: localizations.homeLoadingLabel,
            ),
            HomeStatus.failure => AppErrorState(
              key: const ValueKey<String>('home-error'),
              message: localizations.homeUnexpectedError,
              retryLabel: localizations.homeRetryAction,
              onRetry: () {
                ref.read(homeViewModelProvider.notifier).loadOverview();
              },
            ),
            HomeStatus.ready => _HomeContent(state: state),
          },
        ),
      ),
    );
  }
}

class _HomeContent extends StatelessWidget {
  const _HomeContent({required this.state});

  final HomeState state;

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final overview = state.overview;

    if (overview == null) {
      return const SizedBox.shrink();
    }

    return ListView(
      children: <Widget>[
        AppContentFrame(
          maxWidth: 760,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              EnvironmentBadge(
                label: localizations.homeEnvironmentLabel,
                value: overview.environmentName,
              ),
              const SizedBox(height: AppSpacing.lg),
              HomeOverviewPanel(
                headline: localizations.homeHeadline,
                description: localizations.homeDescription,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
