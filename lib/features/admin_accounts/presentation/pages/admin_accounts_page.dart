import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:green_warrior_app/app/router/route_names.dart';
import 'package:green_warrior_app/app/theme/app_colors.dart';
import 'package:green_warrior_app/app/theme/app_spacing.dart';
import 'package:green_warrior_app/core/network/access_token_holder.dart';
import 'package:green_warrior_app/core/widgets/app_content_frame.dart';
import 'package:green_warrior_app/core/widgets/app_error_state.dart';
import 'package:green_warrior_app/core/widgets/app_exit_confirmation_dialog.dart';
import 'package:green_warrior_app/core/widgets/app_loading_state.dart';
import 'package:green_warrior_app/features/admin_accounts/domain/entities/admin_nursery_summary.dart';
import 'package:green_warrior_app/features/admin_accounts/domain/entities/admin_dashboard.dart';
import 'package:green_warrior_app/features/admin_accounts/domain/entities/admin_plant_listing.dart';
import 'package:green_warrior_app/features/admin_accounts/domain/entities/admin_stock_request.dart';
import 'package:green_warrior_app/features/admin_accounts/domain/entities/nursery_account_request.dart';
import 'package:green_warrior_app/features/admin_accounts/presentation/state/admin_accounts_state.dart';
import 'package:green_warrior_app/features/admin_accounts/presentation/view_models/admin_accounts_view_model.dart';
import 'package:green_warrior_app/features/admin_accounts/presentation/widgets/admin_detail_widgets.dart';

enum _AdminSection {
  dashboard,
  stockRequests,
  dispatch,
  plants,
  nurseries,
  approvals,
}

const List<_AdminSection> _adminNavigationSections = <_AdminSection>[
  _AdminSection.dashboard,
  _AdminSection.stockRequests,
  _AdminSection.dispatch,
  _AdminSection.plants,
  _AdminSection.nurseries,
];

const double _adminIconXs = 14;
const double _adminIconSm = 18;
const double _adminIconMd = 21;
const double _adminTextXs = 11;
const double _adminTextSm = 12;
const double _adminTextMd = 13;
const double _adminTextLg = 15;
const double _adminTextXl = 19;
const double _adminMetricText = 24;

class AdminAccountsPage extends ConsumerStatefulWidget {
  const AdminAccountsPage({super.key, this.onLogout});

  final Future<void> Function()? onLogout;

  @override
  ConsumerState<AdminAccountsPage> createState() => _AdminAccountsPageState();
}

class _AdminAccountsPageState extends ConsumerState<AdminAccountsPage> {
  _AdminSection _section = _AdminSection.dashboard;

  @override
  void initState() {
    super.initState();
    Future<void>.microtask(() {
      ref.read(adminAccountsViewModelProvider.notifier).load();
    });
  }

  void _openSection(_AdminSection section) {
    setState(() => _section = section);
    _loadSection(section, force: true);
  }

  Future<void> _loadSection(_AdminSection section, {bool force = false}) {
    final notifier = ref.read(adminAccountsViewModelProvider.notifier);
    return switch (section) {
      _AdminSection.dashboard => notifier.load(),
      _AdminSection.approvals => notifier.loadApprovals(force: force),
      _AdminSection.dispatch => notifier.load(),
      _AdminSection.plants => notifier.loadPlants(force: force),
      _AdminSection.nurseries => Future.wait(<Future<void>>[
        notifier.loadNurseries(force: force),
        notifier.loadApprovals(force: force),
      ]).then((_) {}),
      _AdminSection.stockRequests => notifier.loadStockRequests(force: force),
    };
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(adminAccountsViewModelProvider);

    ref.listen(adminAccountsViewModelProvider, (previous, next) {
      final message = next.errorMessage;
      if (message != null && message != previous?.errorMessage) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(message)));
      }
    });

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          _handleBack();
        }
      },
      child: Scaffold(
        appBar:
            _section == _AdminSection.dashboard ||
                _section == _AdminSection.stockRequests
            ? null
            : AppBar(
                title: const Text('Admin operator'),
                actions: widget.onLogout == null
                    ? null
                    : <Widget>[
                        IconButton(
                          tooltip: 'Logout',
                          onPressed: widget.onLogout,
                          icon: const Icon(Icons.logout, size: _adminIconMd),
                        ),
                      ],
              ),
        bottomNavigationBar: NavigationBarTheme(
          data: NavigationBarTheme.of(context).copyWith(
            height: 62,
            iconTheme: WidgetStateProperty.resolveWith<IconThemeData>((states) {
              return IconThemeData(
                size: states.contains(WidgetState.selected)
                    ? _adminIconMd
                    : _adminIconSm,
              );
            }),
            labelTextStyle: WidgetStateProperty.resolveWith<TextStyle>((
              states,
            ) {
              return TextStyle(
                fontSize: 10,
                fontWeight: states.contains(WidgetState.selected)
                    ? FontWeight.w800
                    : FontWeight.w600,
                height: 1.05,
              );
            }),
          ),
          child: NavigationBar(
            selectedIndex: _adminNavigationSections.indexOf(_section),
            labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
            onDestinationSelected: (index) {
              _openSection(_adminNavigationSections[index]);
            },
            destinations: const <NavigationDestination>[
              NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home),
                label: 'Overview',
              ),
              NavigationDestination(
                icon: Icon(Icons.format_list_bulleted_outlined),
                selectedIcon: Icon(Icons.format_list_bulleted),
                label: 'Requests',
                tooltip: 'Stock Requests',
              ),
              NavigationDestination(
                icon: Icon(Icons.local_shipping_outlined),
                selectedIcon: Icon(Icons.local_shipping),
                label: 'Dispatch',
              ),
              NavigationDestination(
                icon: Icon(Icons.eco_outlined),
                selectedIcon: Icon(Icons.eco),
                label: 'Listings',
              ),
              NavigationDestination(
                icon: Icon(Icons.person_outline),
                selectedIcon: Icon(Icons.person),
                label: 'Network',
              ),
            ],
          ),
        ),
        body: switch (state.status) {
          AdminAccountsStatus.initial || AdminAccountsStatus.loading =>
            const AppLoadingState(label: 'Loading operator overview...'),
          AdminAccountsStatus.failure => AppErrorState(
            message:
                state.errorMessage ?? 'Could not load the operator overview.',
            retryLabel: 'Retry',
            onRetry: () =>
                ref.read(adminAccountsViewModelProvider.notifier).load(),
          ),
          AdminAccountsStatus.ready || AdminAccountsStatus.deciding =>
            _section == _AdminSection.dashboard
                ? RefreshIndicator(
                    onRefresh: () => _loadSection(_section, force: true),
                    child: _DashboardTab(
                      state: state,
                      onOpenSection: _openSection,
                      onLogout: widget.onLogout,
                    ),
                  )
                : SafeArea(
                    child: RefreshIndicator(
                      onRefresh: () => _loadSection(_section, force: true),
                      child: _AdminSectionPage(section: _section, state: state),
                    ),
                  ),
        },
      ),
    );
  }

  Future<void> _handleBack() async {
    if (_section != _AdminSection.dashboard) {
      _openSection(_AdminSection.dashboard);
      return;
    }
    final shouldExit = await showAppExitConfirmationDialog(context);
    if (shouldExit && mounted) {
      await SystemNavigator.pop();
    }
  }
}

class _DashboardTab extends StatelessWidget {
  const _DashboardTab({
    required this.state,
    required this.onOpenSection,
    required this.onLogout,
  });

  final AdminAccountsState state;
  final ValueChanged<_AdminSection> onOpenSection;
  final Future<void> Function()? onLogout;

  @override
  Widget build(BuildContext context) {
    final dashboard = state.dashboard;
    if (dashboard == null) {
      return const AppLoadingState(label: 'Loading dashboard...');
    }
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      children: <Widget>[
        _OperatorOverviewHeader(dashboard: dashboard, onLogout: onLogout),
        AppContentFrame(
          maxWidth: 640,
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.md,
            AppSpacing.md,
            AppSpacing.xxl,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const _DashboardSectionTitle('Needs operator action'),
              const SizedBox(height: AppSpacing.sm),
              _PriorityRequestCard(request: dashboard.priorityRequest),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: <Widget>[
                  Expanded(
                    child: _DashboardActionCard(
                      value: dashboard.approvalCount,
                      label: 'Listings to approve',
                      onTap: () => onOpenSection(_AdminSection.plants),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: _DashboardActionCard(
                      value: dashboard.openRequestCount,
                      label: 'Requests Pending',
                      onTap: () => onOpenSection(_AdminSection.stockRequests),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              const _DashboardSectionTitle('Network health'),
              const SizedBox(height: AppSpacing.sm),
              _NetworkHealthCard(dashboard: dashboard),
            ],
          ),
        ),
      ],
    );
  }
}

class _OperatorOverviewHeader extends StatelessWidget {
  const _OperatorOverviewHeader({
    required this.dashboard,
    required this.onLogout,
  });

  final AdminDashboard dashboard;
  final Future<void> Function()? onLogout;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      color: AppColors.operatorHeader,
      child: SafeArea(
        bottom: false,
        child: AppContentFrame(
          maxWidth: 640,
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.md,
            AppSpacing.lg,
            AppSpacing.lg,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  const Icon(
                    Icons.local_florist_outlined,
                    color: Colors.white,
                    size: _adminIconMd,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      'GreenWarriors · operator',
                      style: textTheme.bodySmall?.copyWith(
                        color: Colors.white70,
                        fontWeight: FontWeight.w700,
                        fontSize: _adminTextSm,
                      ),
                    ),
                  ),
                  const _LiveStatus(),
                  if (onLogout != null) ...<Widget>[
                    const SizedBox(width: AppSpacing.xs),
                    IconButton(
                      tooltip: 'Logout',
                      onPressed: onLogout,
                      icon: const Icon(
                        Icons.logout,
                        color: Colors.white,
                        size: _adminIconMd,
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Network overview',
                style: textTheme.titleLarge?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: _adminTextXl,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Row(
                children: <Widget>[
                  Expanded(
                    child: _OverviewMetric(
                      value: dashboard.openRequestCount,
                      label: 'Open',
                    ),
                  ),
                  Expanded(
                    child: _OverviewMetric(
                      value: dashboard.matchingRequestCount,
                      label: 'Matching',
                    ),
                  ),
                  Expanded(
                    child: _OverviewMetric(
                      value: dashboard.inTransitRequestCount,
                      label: 'In transit',
                    ),
                  ),
                  Expanded(
                    child: _OverviewMetric(
                      value: dashboard.completedTodayCount,
                      label: 'Done today',
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LiveStatus extends StatelessWidget {
  const _LiveStatus();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white24,
        borderRadius: BorderRadius.circular(999),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(Icons.circle, color: Colors.white, size: 8),
          SizedBox(width: 5),
          Text(
            'Live',
            style: TextStyle(
              color: Colors.white,
              fontSize: _adminTextXs,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _OverviewMetric extends StatelessWidget {
  const _OverviewMetric({required this.value, required this.label});

  final int value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          '$value',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            color: Colors.white,
            fontSize: _adminMetricText,
            fontWeight: FontWeight.w400,
          ),
        ),
        const SizedBox(height: 1),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Colors.white70,
            fontSize: _adminTextXs,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _DashboardSectionTitle extends StatelessWidget {
  const _DashboardSectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: Theme.of(context).textTheme.labelLarge?.copyWith(
        color: AppColors.textMuted,
        fontSize: _adminTextSm,
        fontWeight: FontWeight.w800,
        letterSpacing: 1.2,
      ),
    );
  }
}

class _PriorityRequestCard extends StatelessWidget {
  const _PriorityRequestCard({required this.request});

  final AdminStockRequest? request;

  @override
  Widget build(BuildContext context) {
    final priorityRequest = request;
    if (priorityRequest == null) {
      return const _EmptyPanel(text: 'No unmatched stock requests.');
    }
    final requestCode = priorityRequest.id.length > 4
        ? 'REQ-…${priorityRequest.id.substring(priorityRequest.id.length - 4).toUpperCase()}'
        : 'REQ-${priorityRequest.id.toUpperCase()}';
    final details = <String>[
      '${priorityRequest.plantName} × ${priorityRequest.quantity}',
      if (priorityRequest.specification?.isNotEmpty ?? false)
        priorityRequest.specification!,
    ].join(' · ');
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(AppRadii.lg + 6),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadii.lg + 6),
        onTap: () => context.pushNamed(
          RouteNames.adminStockMatch,
          pathParameters: <String, String>{'requestId': priorityRequest.id},
        ),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.operatorAction, width: 1.5),
            borderRadius: BorderRadius.circular(AppRadii.lg + 6),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: AppSpacing.xs,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.operatorAction,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: const Text(
                      'New · unmatched',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: _adminTextXs,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    requestCode,
                    style: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: _adminTextXs,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  if (_hasReferencePhoto(priorityRequest)) ...<Widget>[
                    AdminPhotoThumbnail(
                      key: ValueKey<String>(
                        'admin-priority-request-photo-${priorityRequest.id}',
                      ),
                      url: priorityRequest.referencePhotoUrl,
                      size: 64,
                      iconSize: 28,
                    ),
                    const SizedBox(width: AppSpacing.md),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          details,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(
                                fontSize: _adminTextLg,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          '${priorityRequest.requestingNursery?.nurseryName ?? 'Nursery'} · needs match',
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                color: AppColors.textMuted,
                                fontSize: _adminTextMd,
                              ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

bool _hasReferencePhoto(AdminStockRequest request) {
  final url = request.referencePhotoUrl?.trim();
  return url != null && url.isNotEmpty;
}

class _DashboardActionCard extends StatelessWidget {
  const _DashboardActionCard({
    required this.value,
    required this.label,
    required this.onTap,
  });

  final int value;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(AppRadii.lg + 4),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadii.lg + 4),
        child: Container(
          constraints: const BoxConstraints(minHeight: 98),
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.outlineWarm),
            borderRadius: BorderRadius.circular(AppRadii.lg + 4),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Text(
                '$value',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontSize: _adminMetricText,
                  fontWeight: FontWeight.w400,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                label,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textMuted,
                  fontSize: _adminTextMd,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NetworkHealthCard extends StatelessWidget {
  const _NetworkHealthCard({required this.dashboard});

  final AdminDashboard dashboard;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.outlineWarm),
        borderRadius: BorderRadius.circular(AppRadii.lg + 4),
      ),
      child: Column(
        children: <Widget>[
          _HealthMetric(
            label: 'Verified nurseries',
            value:
                '${dashboard.verifiedNurseryCount} / ${dashboard.totalNurseryCount}',
          ),
          const Divider(height: AppSpacing.lg, color: AppColors.outlineWarm),
          _HealthMetric(
            label: 'Stock updated < 30 days',
            value:
                '${dashboard.recentlyUpdatedNurseryCount} / ${dashboard.totalNurseryCount}',
          ),
        ],
      ),
    );
  }
}

class _HealthMetric extends StatelessWidget {
  const _HealthMetric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.textMuted,
              fontSize: _adminTextMd,
            ),
          ),
        ),
        Text(
          value,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontSize: _adminTextMd,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

class _AdminSectionPage extends StatelessWidget {
  const _AdminSectionPage({required this.section, required this.state});

  final _AdminSection section;
  final AdminAccountsState state;

  @override
  Widget build(BuildContext context) {
    final isLoading = state.status == AdminAccountsStatus.deciding;
    final isLoaded = switch (section) {
      _AdminSection.dashboard => state.dashboard != null,
      _AdminSection.approvals => state.approvalsLoaded,
      _AdminSection.dispatch => true,
      _AdminSection.plants => state.plantsLoaded,
      _AdminSection.nurseries => state.nurseriesLoaded && state.approvalsLoaded,
      _AdminSection.stockRequests => state.stockRequestsLoaded,
    };
    if (section == _AdminSection.stockRequests) {
      return _RequestQueuePage(
        requests: state.stockRequests,
        isLoading: isLoading && !isLoaded,
      );
    }
    return ListView(
      children: <Widget>[
        AppContentFrame(
          maxWidth: 960,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              _SectionTitle(section: section),
              const SizedBox(height: AppSpacing.md),
              SizedBox(
                height: MediaQuery.sizeOf(context).height * 0.68,
                child: !isLoaded && isLoading
                    ? const AppLoadingState(label: 'Loading section...')
                    : switch (section) {
                        _AdminSection.dashboard => const SizedBox.shrink(),
                        _AdminSection.approvals => _ApprovalsTab(state: state),
                        _AdminSection.dispatch => const _DispatchEmptyTab(),
                        _AdminSection.plants => _ListingsPager(state: state),
                        _AdminSection.nurseries => _NetworkPager(state: state),
                        _AdminSection.stockRequests => _StockRequestsTab(
                          requests: state.stockRequests,
                        ),
                      },
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.section});

  final _AdminSection section;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final title = switch (section) {
      _AdminSection.dashboard => 'Dashboard',
      _AdminSection.approvals => 'Approvals',
      _AdminSection.dispatch => 'Dispatch',
      _AdminSection.plants => 'Listings',
      _AdminSection.nurseries => 'Network',
      _AdminSection.stockRequests => 'Stock requests',
    };
    final subtitle = switch (section) {
      _AdminSection.dashboard => 'Operator overview and quick actions.',
      _AdminSection.approvals => 'Nursery account requests waiting for review.',
      _AdminSection.dispatch => 'Driver dispatch workspace will appear here.',
      _AdminSection.plants =>
        'Review live and pending stock listings in the network.',
      _AdminSection.nurseries =>
        'Approved suppliers and nursery account approvals.',
      _AdminSection.stockRequests =>
        'Incoming sourcing requests with admin-only nursery details.',
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          title,
          style: const TextStyle(
            fontSize: _adminTextLg,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          subtitle,
          style: TextStyle(
            color: colorScheme.onSurfaceVariant,
            fontSize: _adminTextMd,
            height: 1.35,
          ),
        ),
      ],
    );
  }
}

enum _RequestQueueFilter { all, newOnly, matching, inTransit }

class _RequestQueuePage extends StatefulWidget {
  const _RequestQueuePage({required this.requests, required this.isLoading});

  final List<AdminStockRequest> requests;
  final bool isLoading;

  @override
  State<_RequestQueuePage> createState() => _RequestQueuePageState();
}

class _RequestQueuePageState extends State<_RequestQueuePage> {
  _RequestQueueFilter _filter = _RequestQueueFilter.all;

  @override
  Widget build(BuildContext context) {
    final requests = widget.requests.toList()
      ..sort((a, b) {
        final aCreated = a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        final bCreated = b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        return aCreated.compareTo(bCreated);
      });
    final filtered = requests
        .where((request) => _matchesFilter(request, _filter))
        .toList();
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      children: <Widget>[
        const _RequestQueueHeader(),
        _RequestQueueFilters(
          requests: requests,
          selected: _filter,
          onSelected: (filter) => setState(() => _filter = filter),
        ),
        const Divider(height: 1, color: AppColors.outlineWarm),
        const Padding(
          padding: EdgeInsets.fromLTRB(30, 9, 30, 10),
          child: Text(
            'Oldest first · fairness order',
            style: TextStyle(
              color: AppColors.textMuted,
              fontSize: _adminTextSm,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        if (widget.isLoading)
          const Padding(
            padding: EdgeInsets.all(AppSpacing.lg),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (filtered.isEmpty)
          const Padding(
            padding: EdgeInsets.all(AppSpacing.lg),
            child: _EmptyPanel(text: 'No requests in this queue.'),
          )
        else
          ...filtered.map(
            (request) => _RequestQueueTile(
              request: request,
              onTap: () => context.pushNamed(
                RouteNames.adminStockMatch,
                pathParameters: <String, String>{'requestId': request.id},
              ),
            ),
          ),
      ],
    );
  }

  bool _matchesFilter(AdminStockRequest request, _RequestQueueFilter filter) {
    return switch (filter) {
      _RequestQueueFilter.all => true,
      _RequestQueueFilter.newOnly => request.status == 'NEW',
      _RequestQueueFilter.matching =>
        request.status == 'MATCHED' ||
            request.status == 'PARTIALLY_MATCHED' ||
            request.status == 'STOCK_LOCATED',
      _RequestQueueFilter.inTransit =>
        request.status == 'IN_TRANSIT' || request.status == 'DISPATCHED',
    };
  }
}

class _RequestQueueHeader extends StatelessWidget {
  const _RequestQueueHeader();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.operatorHeader,
      padding: const EdgeInsets.fromLTRB(30, 24, 30, 30),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: <Widget>[
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'GreenWarriors · operator',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: _adminTextSm,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Request queue',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: _adminTextXl,
                    fontWeight: FontWeight.w800,
                    height: 1.1,
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 46,
            height: 34,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.22),
              borderRadius: BorderRadius.circular(999),
            ),
            child: const Icon(
              Icons.filter_alt_outlined,
              color: Colors.white,
              size: _adminIconMd,
            ),
          ),
        ],
      ),
    );
  }
}

class _RequestQueueFilters extends StatelessWidget {
  const _RequestQueueFilters({
    required this.requests,
    required this.selected,
    required this.onSelected,
  });

  final List<AdminStockRequest> requests;
  final _RequestQueueFilter selected;
  final ValueChanged<_RequestQueueFilter> onSelected;

  @override
  Widget build(BuildContext context) {
    final chips = <(_RequestQueueFilter, String, int)>[
      (_RequestQueueFilter.all, 'All', requests.length),
      (
        _RequestQueueFilter.newOnly,
        'New',
        requests.where((request) => request.status == 'NEW').length,
      ),
      (
        _RequestQueueFilter.matching,
        'Matching',
        requests
            .where(
              (request) =>
                  request.status == 'MATCHED' ||
                  request.status == 'PARTIALLY_MATCHED' ||
                  request.status == 'STOCK_LOCATED',
            )
            .length,
      ),
      (
        _RequestQueueFilter.inTransit,
        'In transit',
        requests
            .where(
              (request) =>
                  request.status == 'IN_TRANSIT' ||
                  request.status == 'DISPATCHED',
            )
            .length,
      ),
    ];
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(30, 14, 20, 14),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: chips
              .map(
                (chip) => Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: _RequestQueueChip(
                    label: '${chip.$2} · ${chip.$3}',
                    selected: selected == chip.$1,
                    onTap: () => onSelected(chip.$1),
                  ),
                ),
              )
              .toList(),
        ),
      ),
    );
  }
}

class _RequestQueueChip extends StatelessWidget {
  const _RequestQueueChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.authPrimary : const Color(0xFFF0ECE4),
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.outlineWarm),
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: selected ? Colors.white : AppColors.authPrimary,
              fontSize: _adminTextSm,
              fontWeight: FontWeight.w800,
              height: 1,
            ),
          ),
        ),
      ),
    );
  }
}

class _RequestQueueTile extends StatelessWidget {
  const _RequestQueueTile({required this.request, required this.onTap});

  final AdminStockRequest request;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final nursery = request.requestingNursery;
    return Material(
      color: Colors.white,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.fromLTRB(30, 18, 28, 18),
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: AppColors.outlineWarm)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              AdminPhotoThumbnail(
                key: ValueKey<String>(
                  'admin-request-queue-photo-${request.id}',
                ),
                url: request.referencePhotoUrl,
                size: 58,
                iconSize: 24,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        _RequestQueueStatusPill(status: request.status),
                        const SizedBox(width: 10),
                        Text(
                          _shortRequestCode(request.id),
                          style: const TextStyle(
                            color: AppColors.textMuted,
                            fontSize: _adminTextMd,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 9),
                    Text(
                      _requestQueueTitle(request),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.authPrimary,
                        fontSize: _adminTextLg,
                        fontWeight: FontWeight.w800,
                        height: 1.12,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'by ${nursery?.nurseryName ?? 'Nursery'} · ${_relativeTime(request.createdAt)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textMuted,
                        fontSize: _adminTextMd,
                        fontWeight: FontWeight.w600,
                        height: 1.15,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              const SizedBox(
                height: 58,
                child: Center(
                  child: Icon(
                    Icons.chevron_right,
                    color: Color(0xFF9D968B),
                    size: _adminIconMd,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RequestQueueStatusPill extends StatelessWidget {
  const _RequestQueueStatusPill({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final color = _statusColor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        _statusLabel(status),
        style: const TextStyle(
          color: Colors.white,
          fontSize: _adminTextSm,
          fontWeight: FontWeight.w800,
          height: 1,
        ),
      ),
    );
  }
}

class _StockRequestsTab extends StatelessWidget {
  const _StockRequestsTab({required this.requests});

  final List<AdminStockRequest> requests;

  @override
  Widget build(BuildContext context) {
    if (requests.isEmpty) {
      return const _EmptyPanel(text: 'No stock requests yet.');
    }
    return ListView.separated(
      itemBuilder: (context, index) => _AdminStockRequestTile(
        request: requests[index],
        onTap: () => context.pushNamed(
          RouteNames.adminStockMatch,
          pathParameters: <String, String>{'requestId': requests[index].id},
        ),
      ),
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemCount: requests.length,
    );
  }
}

class _ListingsPager extends StatelessWidget {
  const _ListingsPager({required this.state});

  final AdminAccountsState state;

  @override
  Widget build(BuildContext context) {
    final liveListings = state.plantInventory
        .where((listing) => listing.approvalStatus != 'PENDING_APPROVAL')
        .toList();
    final pendingListings = state.plantInventory
        .where((listing) => listing.approvalStatus == 'PENDING_APPROVAL')
        .toList();
    return _AdminPager(
      tabs: <Tab>[
        Tab(text: 'Live · ${liveListings.length}'),
        Tab(text: 'Pending · ${pendingListings.length}'),
      ],
      children: <Widget>[
        _PlantsTab(listings: liveListings, emptyText: 'No live listings yet.'),
        _PlantsTab(
          listings: pendingListings,
          emptyText: 'No pending listings.',
        ),
      ],
    );
  }
}

class _NetworkPager extends StatelessWidget {
  const _NetworkPager({required this.state});

  final AdminAccountsState state;

  @override
  Widget build(BuildContext context) {
    return _AdminPager(
      tabs: <Tab>[
        Tab(text: 'Nurseries · ${state.nurseries.length}'),
        Tab(text: 'Pending · ${state.requests.length}'),
      ],
      children: <Widget>[
        _NurseriesTab(state: state),
        _ApprovalsTab(state: state),
      ],
    );
  }
}

class _AdminPager extends StatelessWidget {
  const _AdminPager({required this.tabs, required this.children});

  final List<Tab> tabs;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: tabs.length,
      child: Column(
        children: <Widget>[
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: AppColors.outlineWarm),
              borderRadius: BorderRadius.circular(999),
            ),
            child: TabBar(
              tabs: tabs,
              indicatorSize: TabBarIndicatorSize.tab,
              dividerColor: Colors.transparent,
              indicator: BoxDecoration(
                color: AppColors.authPrimary,
                borderRadius: BorderRadius.circular(999),
              ),
              labelColor: Colors.white,
              unselectedLabelColor: AppColors.textMuted,
              labelStyle: const TextStyle(
                fontSize: _adminTextSm,
                fontWeight: FontWeight.w800,
              ),
              unselectedLabelStyle: const TextStyle(
                fontSize: _adminTextSm,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Expanded(child: TabBarView(children: children)),
        ],
      ),
    );
  }
}

class _DispatchEmptyTab extends StatelessWidget {
  const _DispatchEmptyTab();

  @override
  Widget build(BuildContext context) {
    return const _EmptyPanel(text: 'No dispatch items yet.');
  }
}

class _AdminStockRequestTile extends StatelessWidget {
  const _AdminStockRequestTile({required this.request, required this.onTap});

  final AdminStockRequest request;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final nursery = request.requestingNursery;
    return _AdminListTile(
      onTap: onTap,
      leading: _PlantThumb(url: request.referencePhotoUrl),
      title: '${request.plantName} x ${request.quantity}',
      subtitle: Text(
        [
          request.category,
          request.specification,
          nursery?.nurseryName,
          nursery?.city,
        ].whereType<String>().where((value) => value.isNotEmpty).join(' · '),
      ),
      trailing: _RequestStatusPill(
        status: _formatRequestStatus(request.status),
        matched: request.matchedQuantity,
        quantity: request.quantity,
      ),
    );
  }
}

class _ApprovalsTab extends StatelessWidget {
  const _ApprovalsTab({required this.state});

  final AdminAccountsState state;

  @override
  Widget build(BuildContext context) {
    if (state.requests.isEmpty) {
      return const _EmptyQueue();
    }
    return ListView(
      children: state.requests
          .map(
            (request) => _AccountRequestCard(
              request: request,
              isBusy: state.isBusy,
              onOpenDetail: () => _openAccountRequestDetail(context, request),
            ),
          )
          .toList(),
    );
  }

  Future<void> _openAccountRequestDetail(
    BuildContext context,
    NurseryAccountRequest request,
  ) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      useSafeArea: true,
      builder: (_) => _AccountRequestDetailSheet(request: request),
    );
  }
}

class _PlantsTab extends StatelessWidget {
  const _PlantsTab({
    required this.listings,
    this.emptyText = 'No plant inventory yet.',
  });

  final List<AdminPlantListing> listings;
  final String emptyText;

  @override
  Widget build(BuildContext context) {
    if (listings.isEmpty) {
      return _EmptyPanel(text: emptyText);
    }
    return ListView.separated(
      itemBuilder: (context, index) => _AdminPlantTile(
        listing: listings[index],
        onTap: () => context.pushNamed(
          RouteNames.adminPlantDetail,
          pathParameters: <String, String>{'plantId': listings[index].id},
        ),
      ),
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemCount: listings.length,
    );
  }
}

class _NurseriesTab extends StatelessWidget {
  const _NurseriesTab({required this.state});

  final AdminAccountsState state;

  @override
  Widget build(BuildContext context) {
    if (state.nurseries.isEmpty) {
      return const _EmptyPanel(text: 'No nurseries found.');
    }
    return ListView.separated(
      itemBuilder: (context, index) {
        final nursery = state.nurseries[index];
        return _NurseryTile(
          nursery: nursery,
          selected: false,
          onTap: () => context.pushNamed(
            RouteNames.adminNurseryDetail,
            pathParameters: <String, String>{'nurseryId': nursery.id},
          ),
        );
      },
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemCount: state.nurseries.length,
    );
  }
}

class _AccountRequestCard extends ConsumerWidget {
  const _AccountRequestCard({
    required this.request,
    required this.isBusy,
    required this.onOpenDetail,
  });

  final NurseryAccountRequest request;
  final bool isBusy;
  final VoidCallback onOpenDetail;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      color: AppColors.surfaceWarm,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadii.lg),
        onTap: onOpenDetail,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: AppColors.success.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(AppRadii.md),
                    ),
                    child: const Icon(
                      Icons.local_florist,
                      color: AppColors.success,
                      size: _adminIconSm,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          request.nurseryName,
                          style: const TextStyle(
                            fontSize: _adminTextLg,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          request.email,
                          style: TextStyle(
                            color: colorScheme.onSurfaceVariant,
                            fontSize: _adminTextMd,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const _PendingPill(),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              _InfoLine(
                icon: Icons.call,
                text: request.contactPhone ?? 'No phone',
              ),
              _InfoLine(
                icon: Icons.place,
                text: [request.addressLine, request.city]
                    .whereType<String>()
                    .where((value) => value.isNotEmpty)
                    .join(', '),
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: <Widget>[
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: isBusy
                          ? null
                          : () => ref
                                .read(adminAccountsViewModelProvider.notifier)
                                .reject(request.userId),
                      icon: const Icon(Icons.close, size: _adminIconSm),
                      label: const Text('Reject'),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: isBusy
                          ? null
                          : () => _confirmApproval(context, ref),
                      icon: const Icon(Icons.check, size: _adminIconSm),
                      label: const Text('Approve'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _confirmApproval(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Approve nursery?'),
          content: Text(
            'Approve ${request.nurseryName} and activate this nursery account.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton.icon(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              icon: const Icon(Icons.check, size: _adminIconSm),
              label: const Text('Approve'),
            ),
          ],
        );
      },
    );
    if (confirmed != true || !context.mounted) {
      return;
    }
    await ref
        .read(adminAccountsViewModelProvider.notifier)
        .approve(request.userId);
  }
}

class _AccountRequestDetailSheet extends ConsumerWidget {
  const _AccountRequestDetailSheet({required this.request});

  final NurseryAccountRequest request;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(adminAccountsViewModelProvider);
    final isBusy = state.isBusy;
    return FractionallySizedBox(
      heightFactor: 0.92,
      child: Column(
        children: <Widget>[
          Container(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 18),
            decoration: const BoxDecoration(
              color: AppColors.operatorHeader,
              borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
            ),
            child: SafeArea(
              bottom: false,
              child: Row(
                children: <Widget>[
                  IconButton(
                    tooltip: 'Close',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close, color: Colors.white),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Pending approval',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: _adminTextSm,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Nursery account',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: _adminTextXl,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const _PendingPill(),
                ],
              ),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
              children: <Widget>[
                _AccountHeroCard(request: request),
                const SizedBox(height: AppSpacing.md),
                _AccountDetailCard(
                  children: <Widget>[
                    _DetailLine(
                      icon: Icons.storefront_outlined,
                      label: 'Nursery name',
                      value: request.nurseryName,
                    ),
                    _DetailLine(
                      icon: Icons.mail_outline,
                      label: 'Account email',
                      value: request.email,
                    ),
                    _DetailLine(
                      icon: Icons.call_outlined,
                      label: 'Phone',
                      value: request.contactPhone ?? '-',
                    ),
                    _DetailLine(
                      icon: Icons.place_outlined,
                      label: 'Address',
                      value: [request.addressLine, request.city]
                          .whereType<String>()
                          .where((v) => v.isNotEmpty)
                          .join(', '),
                    ),
                    _DetailLine(
                      icon: Icons.calendar_today_outlined,
                      label: 'Requested',
                      value: _formatAccountRequestDate(request.createdAt),
                      isLast: true,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceWarm,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Text(
                    'Approve only after checking the nursery identity and contact details. Once approved, this account can access the nursery workspace.',
                    style: TextStyle(
                      color: AppColors.textMuted,
                      fontSize: _adminTextMd,
                      height: 1.4,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.fromLTRB(24, 14, 24, 18),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: AppColors.outlineWarm)),
              ),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: isBusy
                          ? null
                          : () async {
                              final rejected = await ref
                                  .read(adminAccountsViewModelProvider.notifier)
                                  .reject(request.userId);
                              if (rejected && context.mounted) {
                                Navigator.of(context).pop();
                              }
                            },
                      icon: const Icon(Icons.close, size: _adminIconSm),
                      label: const Text('Reject'),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: isBusy
                          ? null
                          : () async {
                              final approved = await ref
                                  .read(adminAccountsViewModelProvider.notifier)
                                  .approve(request.userId);
                              if (approved && context.mounted) {
                                Navigator.of(context).pop();
                              }
                            },
                      icon: const Icon(Icons.check, size: _adminIconSm),
                      label: const Text('Approve'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AccountHeroCard extends StatelessWidget {
  const _AccountHeroCard({required this.request});

  final NurseryAccountRequest request;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surfaceWarm,
        border: Border.all(color: AppColors.outlineWarm),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: AppColors.success.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(22),
            ),
            child: const Icon(
              Icons.storefront,
              color: AppColors.success,
              size: 34,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  request.nurseryName,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.authPrimary,
                    fontSize: _adminTextXl,
                    fontWeight: FontWeight.w900,
                    height: 1.1,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  request.city?.isNotEmpty ?? false
                      ? request.city!
                      : 'Location not provided',
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: _adminTextMd,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AccountDetailCard extends StatelessWidget {
  const _AccountDetailCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.outlineWarm),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(children: children),
    );
  }
}

class _DetailLine extends StatelessWidget {
  const _DetailLine({
    required this.icon,
    required this.label,
    required this.value,
    this.isLast = false,
  });

  final IconData icon;
  final String label;
  final String value;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final displayValue = value.isEmpty ? '-' : value;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        border: isLast
            ? null
            : const Border(bottom: BorderSide(color: AppColors.outlineWarm)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(icon, color: AppColors.textMuted, size: _adminIconSm),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  label,
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: _adminTextSm,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  displayValue,
                  style: const TextStyle(
                    color: AppColors.authPrimary,
                    fontSize: _adminTextMd,
                    fontWeight: FontWeight.w800,
                    height: 1.25,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AdminPlantTile extends ConsumerWidget {
  const _AdminPlantTile({required this.listing, required this.onTap});

  final AdminPlantListing listing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isPending = listing.approvalStatus == 'PENDING_APPROVAL';
    return _AdminListTile(
      onTap: onTap,
      leading: _PlantThumb(url: listing.photoUrl),
      title: listing.plantName,
      subtitle: Text(
        [
          listing.category,
          listing.specification,
          listing.nursery?.nurseryName,
        ].whereType<String>().where((value) => value.isNotEmpty).join(' · '),
      ),
      trailing: isPending
          ? Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                IconButton(
                  tooltip: 'Reject listing',
                  onPressed: () => ref
                      .read(adminAccountsViewModelProvider.notifier)
                      .rejectListing(listing.id),
                  icon: const Icon(
                    Icons.close,
                    color: AppColors.danger,
                    size: _adminIconSm,
                  ),
                ),
                IconButton(
                  tooltip: 'Approve listing',
                  onPressed: () => ref
                      .read(adminAccountsViewModelProvider.notifier)
                      .approveListing(listing.id),
                  icon: const Icon(
                    Icons.check,
                    color: AppColors.success,
                    size: _adminIconSm,
                  ),
                ),
              ],
            )
          : _StockPill(quantity: listing.availableQuantity),
    );
  }
}

class _NurseryTile extends StatelessWidget {
  const _NurseryTile({
    required this.nursery,
    required this.selected,
    required this.onTap,
  });

  final AdminNurserySummary nursery;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return _AdminListTile(
      selected: selected,
      onTap: onTap,
      leading: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: AppColors.success.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(AppRadii.md),
        ),
        child: const Icon(
          Icons.storefront,
          color: AppColors.success,
          size: _adminIconSm,
        ),
      ),
      title: nursery.nurseryName,
      subtitle: Text(
        [
          nursery.city,
          nursery.contactPhone,
        ].whereType<String>().where((value) => value.isNotEmpty).join(' · '),
      ),
      trailing: const Icon(Icons.chevron_right, size: _adminIconSm),
    );
  }
}

class _AdminListTile extends StatelessWidget {
  const _AdminListTile({
    required this.leading,
    required this.title,
    required this.subtitle,
    required this.trailing,
    this.onTap,
    this.selected = false,
  });

  final Widget leading;
  final String title;
  final Widget subtitle;
  final Widget trailing;
  final VoidCallback? onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      color: selected ? colorScheme.secondaryContainer : colorScheme.surface,
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs,
        ),
        leading: leading,
        title: Text(
          title,
          style: const TextStyle(
            fontSize: _adminTextMd,
            fontWeight: FontWeight.w800,
          ),
        ),
        subtitle: DefaultTextStyle.merge(
          style: TextStyle(
            color: colorScheme.onSurfaceVariant,
            fontSize: _adminTextSm,
          ),
          child: subtitle,
        ),
        trailing: trailing,
      ),
    );
  }
}

class _PlantThumb extends ConsumerWidget {
  const _PlantThumb({this.url});

  final String? url;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final imageUrl = url;
    final accessToken = ref.watch(accessTokenHolderProvider).accessToken;
    final headers = accessToken == null
        ? null
        : <String, String>{'Authorization': 'Bearer $accessToken'};
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadii.md),
      child: SizedBox(
        width: 34,
        height: 34,
        child: imageUrl == null
            ? const _PlantThumbPlaceholder()
            : Image.network(
                imageUrl,
                fit: BoxFit.cover,
                headers: headers,
                errorBuilder: (context, error, stackTrace) =>
                    const _PlantThumbPlaceholder(),
              ),
      ),
    );
  }
}

class _PlantThumbPlaceholder extends StatelessWidget {
  const _PlantThumbPlaceholder();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.success.withValues(alpha: 0.12),
      child: const Icon(
        Icons.local_florist,
        color: AppColors.success,
        size: _adminIconSm,
      ),
    );
  }
}

class _StockPill extends StatelessWidget {
  const _StockPill({required this.quantity});

  final int quantity;

  @override
  Widget build(BuildContext context) {
    final color = quantity > 0 ? AppColors.success : AppColors.warning;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        '$quantity',
        style: TextStyle(
          color: color,
          fontSize: _adminTextXs,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _RequestStatusPill extends StatelessWidget {
  const _RequestStatusPill({
    required this.status,
    required this.matched,
    required this.quantity,
  });

  final String status;
  final int matched;
  final int quantity;

  @override
  Widget build(BuildContext context) {
    final color = matched >= quantity ? AppColors.success : AppColors.warning;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        '$status · $matched/$quantity',
        style: TextStyle(
          color: color,
          fontSize: _adminTextXs,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

String _requestQueueTitle(AdminStockRequest request) {
  return '${request.plantName} × ${request.quantity}';
}

String _shortRequestCode(String id) {
  if (id.length <= 4) {
    return 'REQ-${id.toUpperCase()}';
  }
  return 'REQ-…${id.substring(id.length - 4).toUpperCase()}';
}

String _relativeTime(DateTime? createdAt) {
  final created = createdAt;
  if (created == null) {
    return 'just now';
  }
  final difference = DateTime.now().difference(created);
  if (difference.inMinutes < 1) {
    return 'just now';
  }
  if (difference.inMinutes < 60) {
    return '${difference.inMinutes}m ago';
  }
  if (difference.inHours < 24) {
    return '${difference.inHours}h ago';
  }
  return '${difference.inDays}d ago';
}

String _statusLabel(String status) {
  return switch (status) {
    'NEW' => 'New',
    'PARTIALLY_MATCHED' => 'Matching',
    'MATCHED' => 'Matched',
    'STOCK_LOCATED' => 'Stock located',
    'AWAITING_COLLECTION' => 'Awaiting collection',
    'IN_TRANSIT' || 'DISPATCHED' => 'In transit',
    'DELIVERED_PENDING_CONFIRMATION' => 'Delivered',
    'ISSUE_REPORTED' => 'Issue',
    'COMPLETED' => 'Done',
    'CANCELLED' => 'Cancelled',
    _ => 'Review',
  };
}

Color _statusColor(String status) {
  return switch (status) {
    'NEW' => AppColors.operatorAction,
    'PARTIALLY_MATCHED' ||
    'MATCHED' ||
    'AWAITING_COLLECTION' => const Color(0xFFD3921B),
    'STOCK_LOCATED' || 'IN_TRANSIT' || 'DISPATCHED' => const Color(0xFF2D9695),
    'DELIVERED_PENDING_CONFIRMATION' || 'COMPLETED' => AppColors.success,
    'ISSUE_REPORTED' || 'CANCELLED' => AppColors.danger,
    _ => AppColors.textMuted,
  };
}

String _formatRequestStatus(String value) {
  return switch (value) {
    'NEW' => 'New',
    'PARTIALLY_MATCHED' => 'Matching',
    'MATCHED' => 'Matched',
    'DISPATCHED' => 'Dispatch',
    'COMPLETED' => 'Done',
    'CANCELLED' => 'Cancelled',
    _ => 'Review',
  };
}

String _formatAccountRequestDate(DateTime? value) {
  if (value == null) {
    return '-';
  }
  final local = value.toLocal();
  final day = local.day.toString().padLeft(2, '0');
  final month = local.month.toString().padLeft(2, '0');
  final year = local.year.toString();
  return '$day/$month/$year';
}

class _EmptyPanel extends StatelessWidget {
  const _EmptyPanel({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.center,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLowest,
        border: Border.all(color: AppColors.outlineWarm),
        borderRadius: BorderRadius.circular(AppRadii.lg),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: AppColors.textMuted,
          fontSize: _adminTextSm,
        ),
      ),
    );
  }
}

class _PendingPill extends StatelessWidget {
  const _PendingPill();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.warning.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
      ),
      child: const Text(
        'Pending',
        style: TextStyle(
          color: AppColors.warning,
          fontSize: _adminTextXs,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _InfoLine extends StatelessWidget {
  const _InfoLine({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final value = text.isEmpty ? 'No address' : text;
    final colorScheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Row(
        children: <Widget>[
          Icon(icon, size: _adminIconXs, color: colorScheme.onSurfaceVariant),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                color: colorScheme.onSurfaceVariant,
                fontSize: _adminTextSm,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyQueue extends StatelessWidget {
  const _EmptyQueue();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AppRadii.lg),
        border: Border.all(color: AppColors.outlineWarm),
      ),
      child: const Column(
        children: <Widget>[
          Icon(Icons.verified, color: AppColors.success, size: _adminIconMd),
          SizedBox(height: AppSpacing.sm),
          Text(
            'No pending approvals',
            style: TextStyle(
              fontSize: _adminTextMd,
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: AppSpacing.xs),
          Text(
            'New nursery account requests will appear here.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.textMuted,
              fontSize: _adminTextSm,
            ),
          ),
        ],
      ),
    );
  }
}
