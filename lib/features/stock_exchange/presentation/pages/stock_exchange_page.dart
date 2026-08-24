import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:green_warrior_app/app/theme/app_colors.dart';
import 'package:green_warrior_app/app/theme/app_spacing.dart';
import 'package:green_warrior_app/core/network/access_token_holder.dart';
import 'package:green_warrior_app/core/widgets/app_content_frame.dart';
import 'package:green_warrior_app/core/widgets/app_exit_confirmation_dialog.dart';
import 'package:green_warrior_app/features/stock_exchange/domain/entities/nursery_dashboard.dart';
import 'package:green_warrior_app/features/stock_exchange/domain/entities/plant_category.dart';
import 'package:green_warrior_app/features/stock_exchange/domain/entities/plant_listing.dart';
import 'package:green_warrior_app/features/stock_exchange/domain/entities/plant_request_suggestion.dart';
import 'package:green_warrior_app/features/stock_exchange/domain/entities/stock_request.dart';
import 'package:green_warrior_app/features/stock_exchange/presentation/state/stock_exchange_state.dart';
import 'package:green_warrior_app/features/stock_exchange/presentation/view_models/stock_exchange_view_model.dart';
import 'package:image_picker/image_picker.dart';

enum _NurserySection { home, browse, requests, inbox, profile, inventory }

const Color _wireWhite = Color(0xFFFFFEFC);
const Color _wireNote = Color(0xFFF7F2EC);
const Color _wireBorder = Color(0xFFD9D0C4);
const Color _wireText = Color(0xFF29251F);
const Color _wireMuted = Color(0xFF6F685F);
const Color _wireAction = Color(0xFF28231D);
const Color _wireTeal = Color(0xFF2D9695);

class StockExchangePage extends ConsumerStatefulWidget {
  const StockExchangePage({super.key, this.onLogout});

  final Future<void> Function()? onLogout;

  @override
  ConsumerState<StockExchangePage> createState() => _StockExchangePageState();
}

class _StockExchangePageState extends ConsumerState<StockExchangePage> {
  _NurserySection _section = _NurserySection.home;
  PlantCategory _browseCategory = PlantCategory.all;
  Set<PlantCategory> _browseFilterCategories = const <PlantCategory>{};
  bool _browseAvailableOnly = false;
  bool _browseGrid = true;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    Future<void>.microtask(() {
      ref.read(stockExchangeViewModelProvider.notifier).load();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(stockExchangeViewModelProvider);

    ref.listen(stockExchangeViewModelProvider, (previous, next) {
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
          _handleBack(state);
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.surfaceWarm,
        bottomNavigationBar:
            state.selectedRequest == null &&
                state.selectedListing == null &&
                state.submittedRequest == null
            ? NavigationBar(
                selectedIndex: _navigationIndex,
                onDestinationSelected: (index) =>
                    _selectSection(_sectionForNavigationIndex(index)),
                destinations: const <NavigationDestination>[
                  NavigationDestination(
                    icon: Icon(Icons.home_outlined),
                    selectedIcon: Icon(Icons.home),
                    label: 'Home',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.explore_outlined),
                    selectedIcon: Icon(Icons.explore),
                    label: 'Browse',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.format_list_bulleted_outlined),
                    selectedIcon: Icon(Icons.format_list_bulleted),
                    label: 'Requests',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.inbox_outlined),
                    selectedIcon: Icon(Icons.inbox),
                    label: 'Inbox',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.person_outline),
                    selectedIcon: Icon(Icons.person),
                    label: 'Profile',
                  ),
                ],
              )
            : null,
        body: SafeArea(
          child: switch (state.status) {
            StockExchangeStatus.initial || StockExchangeStatus.loading =>
              const Center(child: CircularProgressIndicator()),
            StockExchangeStatus.failure => _NurseryErrorState(
              message: state.errorMessage ?? 'Could not load your dashboard.',
              onRetry: () =>
                  ref.read(stockExchangeViewModelProvider.notifier).load(),
            ),
            StockExchangeStatus.ready ||
            StockExchangeStatus.submitting => _readyBody(state),
          },
        ),
      ),
    );
  }

  int get _navigationIndex {
    return switch (_section) {
      _NurserySection.home => 0,
      _NurserySection.browse => 1,
      _NurserySection.requests => 2,
      _NurserySection.inbox => 3,
      _NurserySection.profile || _NurserySection.inventory => 4,
    };
  }

  _NurserySection _sectionForNavigationIndex(int index) {
    return switch (index) {
      0 => _NurserySection.home,
      1 => _NurserySection.browse,
      2 => _NurserySection.requests,
      3 => _NurserySection.inbox,
      _ => _NurserySection.profile,
    };
  }

  Future<void> _handleBack(StockExchangeState state) async {
    final notifier = ref.read(stockExchangeViewModelProvider.notifier);
    if (state.submittedRequest != null) {
      notifier.clearSubmittedRequest();
      notifier.clearSelectedListing();
      _selectSection(_NurserySection.home);
      return;
    }
    if (state.selectedListing != null) {
      notifier.clearSelectedListing();
      return;
    }
    if (state.selectedRequest != null) {
      notifier.clearSelectedRequest();
      return;
    }
    if (_section != _NurserySection.home) {
      _selectSection(
        _section == _NurserySection.inventory
            ? _NurserySection.profile
            : _NurserySection.home,
      );
      return;
    }
    final shouldExit = await showAppExitConfirmationDialog(context);
    if (shouldExit && mounted) {
      await SystemNavigator.pop();
    }
  }

  Widget _readyBody(StockExchangeState state) {
    final notifier = ref.read(stockExchangeViewModelProvider.notifier);
    final submittedRequest = state.submittedRequest;
    if (submittedRequest != null) {
      return _RequestSubmittedPage(
        request: submittedRequest,
        onTrackRequest: () {
          notifier.clearSubmittedRequest();
          notifier.clearSelectedListing();
          _openRequestDetail(submittedRequest.id);
        },
        onBackHome: () {
          notifier.clearSubmittedRequest();
          notifier.clearSelectedListing();
          _selectSection(_NurserySection.home);
        },
      );
    }
    final selectedListing = state.selectedListing;
    if (selectedListing != null) {
      return _NetworkPlantDetailPage(
        listing: selectedListing,
        isBusy: state.isBusy,
        onBack: notifier.clearSelectedListing,
        onRequest: () => _openListingRequestSheet(context, selectedListing),
      );
    }
    final selectedRequest = state.selectedRequest;
    if (selectedRequest != null) {
      return _RequestStatusPage(
        request: selectedRequest,
        isBusy: state.isBusy,
        onBack: notifier.clearSelectedRequest,
        onConfirm: () => notifier.confirmReceived(selectedRequest.id),
        onReportIssue: (notes) =>
            notifier.reportIssue(selectedRequest.id, notes: notes),
      );
    }
    return _NurseryDashboardContent(
      section: _section,
      state: state,
      searchController: _searchController,
      browseCategory: _browseCategory,
      browseFilterCategories: _browseFilterCategories,
      browseAvailableOnly: _browseAvailableOnly,
      browseGrid: _browseGrid,
      browseHasNext: state.inventoryHasNext,
      browseLoadingMore: state.inventoryLoadingMore,
      onRefresh: _refreshCurrentSection,
      onSearch: _openSearchResults,
      onSearchChanged: (value) {
        setState(() {});
        _loadBrowseInventory(force: true, search: value);
      },
      onViewRequests: () => _selectSection(_NurserySection.requests),
      onOpenRequest: _openRequestDetail,
      onOpenListing: notifier.selectListing,
      onBrowseCategory: _setBrowseCategory,
      onBrowseViewChanged: (grid) => setState(() => _browseGrid = grid),
      onBrowseBack: () => _selectSection(_NurserySection.home),
      onShowBrowseFilters: () => _openBrowseFilters(context),
      onLoadMoreBrowse: () => _loadBrowseInventory(loadMore: true),
      onRequestStock: () => _openRequestSheet(context),
      onUpdateInventory: () => _selectSection(_NurserySection.inventory),
      onInventoryBack: () => _selectSection(_NurserySection.profile),
      onEditInventory: (listing) => _openInventorySheet(context, listing),
      onLogout: widget.onLogout,
    );
  }

  void _selectSection(_NurserySection section) {
    setState(() => _section = section);
    final notifier = ref.read(stockExchangeViewModelProvider.notifier);
    switch (section) {
      case _NurserySection.home ||
          _NurserySection.inbox ||
          _NurserySection.profile:
        notifier.load();
      case _NurserySection.browse:
        _loadBrowseInventory(force: true);
      case _NurserySection.requests:
        notifier.loadRequests(force: true);
      case _NurserySection.inventory:
        notifier.loadMyInventory(force: true);
    }
  }

  Future<void> _refreshCurrentSection() {
    final notifier = ref.read(stockExchangeViewModelProvider.notifier);
    return switch (_section) {
      _NurserySection.home ||
      _NurserySection.inbox ||
      _NurserySection.profile => notifier.load(),
      _NurserySection.browse => _loadBrowseInventory(force: true),
      _NurserySection.requests => notifier.loadRequests(force: true),
      _NurserySection.inventory => notifier.loadMyInventory(force: true),
    };
  }

  Set<PlantCategory> _currentBrowseCategories() {
    if (_browseFilterCategories.isNotEmpty) {
      return _browseFilterCategories;
    }
    return _browseCategory == PlantCategory.all
        ? const <PlantCategory>{}
        : <PlantCategory>{_browseCategory};
  }

  Future<void> _loadBrowseInventory({
    bool force = false,
    bool loadMore = false,
    String? search,
  }) {
    return ref
        .read(stockExchangeViewModelProvider.notifier)
        .loadInventory(
          force: force,
          loadMore: loadMore,
          search: search ?? _searchController.text,
          categories: _currentBrowseCategories(),
          availableOnly: _browseAvailableOnly,
        );
  }

  void _setBrowseCategory(PlantCategory category) {
    setState(() {
      _browseCategory = category;
      _browseFilterCategories = const <PlantCategory>{};
    });
    _loadBrowseInventory(force: true);
  }

  void _openSearchResults(String value) {
    _selectSection(_NurserySection.browse);
  }

  Future<void> _openRequestDetail(String requestId) {
    return ref
        .read(stockExchangeViewModelProvider.notifier)
        .selectRequest(requestId);
  }

  Future<void> _openRequestSheet(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: _wireWhite,
      showDragHandle: false,
      shape: const RoundedRectangleBorder(),
      builder: (_) => const _RequestStockSheet(),
    );
  }

  Future<void> _openListingRequestSheet(
    BuildContext context,
    PlantListing listing,
  ) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _ListingRequestSheet(listing: listing),
    );
  }

  Future<void> _openBrowseFilters(BuildContext context) {
    void updateCategories(Set<PlantCategory> categories) {
      setState(() {
        _browseFilterCategories = Set<PlantCategory>.unmodifiable(categories);
        _browseCategory = categories.length == 1
            ? categories.first
            : PlantCategory.all;
      });
      _loadBrowseInventory(force: true);
    }

    return showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) {
        Set<PlantCategory> selectedCategories = _browseFilterCategories.isEmpty
            ? _browseCategory == PlantCategory.all
                  ? <PlantCategory>{}
                  : <PlantCategory>{_browseCategory}
            : Set<PlantCategory>.of(_browseFilterCategories);
        bool availableOnly = _browseAvailableOnly;

        return StatefulBuilder(
          builder: (context, setSheetState) => SafeArea(
            child: AppContentFrame(
              maxWidth: 560,
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                0,
                AppSpacing.lg,
                AppSpacing.lg,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Filters',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  const Text(
                    'Category',
                    style: TextStyle(
                      color: AppColors.textMuted,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xs,
                    children: PlantCategory.selectable.map((category) {
                      final selected = selectedCategories.contains(category);
                      return FilterChip(
                        selected: selected,
                        showCheckmark: false,
                        label: Text(category.label),
                        selectedColor: AppColors.authPrimary,
                        backgroundColor: Colors.white,
                        labelStyle: TextStyle(
                          color: selected
                              ? Colors.white
                              : AppColors.authPrimary,
                          fontWeight: FontWeight.w800,
                        ),
                        onSelected: (value) {
                          setSheetState(() {
                            selectedCategories = Set<PlantCategory>.of(
                              selectedCategories,
                            );
                            if (value) {
                              selectedCategories.add(category);
                            } else {
                              selectedCategories.remove(category);
                            }
                          });
                          updateCategories(selectedCategories);
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  const Text(
                    'Availability',
                    style: TextStyle(
                      color: AppColors.textMuted,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  FilterChip(
                    selected: availableOnly,
                    showCheckmark: false,
                    label: const Text('Available'),
                    selectedColor: AppColors.authPrimary,
                    backgroundColor: Colors.white,
                    labelStyle: TextStyle(
                      color: availableOnly
                          ? Colors.white
                          : AppColors.authPrimary,
                      fontWeight: FontWeight.w800,
                    ),
                    onSelected: (value) {
                      setSheetState(() => availableOnly = value);
                      setState(() => _browseAvailableOnly = value);
                      _loadBrowseInventory(force: true);
                    },
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Row(
                    children: <Widget>[
                      TextButton(
                        onPressed: () {
                          setSheetState(() {
                            selectedCategories = <PlantCategory>{};
                            availableOnly = false;
                          });
                          updateCategories(selectedCategories);
                          setState(() => _browseAvailableOnly = false);
                        },
                        child: const Text('Reset'),
                      ),
                      const Spacer(),
                      FilledButton(
                        onPressed: () => Navigator.of(sheetContext).pop(),
                        child: const Text('Done'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _openInventorySheet(
    BuildContext context, [
    PlantListing? listing,
  ]) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.white,
      showDragHandle: false,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      builder: (_) => _InventorySheet(listing: listing),
    );
  }
}

class _NurseryErrorState extends StatelessWidget {
  const _NurseryErrorState({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: AppSpacing.md),
            FilledButton(onPressed: onRetry, child: const Text('Retry')),
          ],
        ),
      ),
    );
  }
}

class _NurseryDashboardContent extends StatelessWidget {
  const _NurseryDashboardContent({
    required this.section,
    required this.state,
    required this.searchController,
    required this.browseCategory,
    required this.browseFilterCategories,
    required this.browseAvailableOnly,
    required this.browseGrid,
    required this.browseHasNext,
    required this.browseLoadingMore,
    required this.onRefresh,
    required this.onSearch,
    required this.onSearchChanged,
    required this.onViewRequests,
    required this.onOpenRequest,
    required this.onOpenListing,
    required this.onBrowseCategory,
    required this.onBrowseViewChanged,
    required this.onBrowseBack,
    required this.onShowBrowseFilters,
    required this.onLoadMoreBrowse,
    required this.onRequestStock,
    required this.onUpdateInventory,
    required this.onInventoryBack,
    required this.onEditInventory,
    required this.onLogout,
  });

  final _NurserySection section;
  final StockExchangeState state;
  final TextEditingController searchController;
  final PlantCategory browseCategory;
  final Set<PlantCategory> browseFilterCategories;
  final bool browseAvailableOnly;
  final bool browseGrid;
  final bool browseHasNext;
  final bool browseLoadingMore;
  final Future<void> Function() onRefresh;
  final ValueChanged<String> onSearch;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onViewRequests;
  final ValueChanged<String> onOpenRequest;
  final ValueChanged<PlantListing> onOpenListing;
  final ValueChanged<PlantCategory> onBrowseCategory;
  final ValueChanged<bool> onBrowseViewChanged;
  final VoidCallback onBrowseBack;
  final VoidCallback onShowBrowseFilters;
  final VoidCallback onLoadMoreBrowse;
  final VoidCallback onRequestStock;
  final VoidCallback onUpdateInventory;
  final VoidCallback onInventoryBack;
  final ValueChanged<PlantListing?> onEditInventory;
  final Future<void> Function()? onLogout;

  @override
  Widget build(BuildContext context) {
    final dashboard = state.dashboard;
    if (dashboard == null) {
      return const Center(child: CircularProgressIndicator());
    }
    final content = switch (section) {
      _NurserySection.home => _NurseryHomeTab(
        dashboard: dashboard,
        onViewRequests: onViewRequests,
        onOpenRequest: onOpenRequest,
      ),
      _NurserySection.browse => _NetworkCatalogueTab(
        listings: state.inventory,
        searchController: searchController,
        searchQuery: searchController.text,
        selectedCategory: browseCategory,
        selectedFilterCategories: browseFilterCategories,
        availableOnly: browseAvailableOnly,
        useGrid: browseGrid,
        isLoaded: state.inventoryLoaded,
        hasNext: browseHasNext,
        isLoadingMore: browseLoadingMore,
        onOpenListing: onOpenListing,
        onSearchChanged: onSearchChanged,
        onCategoryChanged: onBrowseCategory,
        onViewChanged: onBrowseViewChanged,
        onBack: onBrowseBack,
        onShowFilters: onShowBrowseFilters,
        onLoadMore: onLoadMoreBrowse,
      ),
      _NurserySection.requests => _RequestsTab(
        requests: state.requests,
        isLoaded: state.requestsLoaded,
        onRequestStock: onRequestStock,
        onOpenRequest: onOpenRequest,
      ),
      _NurserySection.inbox => _ActivityInbox(
        activity: dashboard.recentActivity,
        onViewRequests: onViewRequests,
        onOpenRequest: onOpenRequest,
      ),
      _NurserySection.profile => _ProfileTab(
        nurseryName: dashboard.nurseryName,
        onUpdateInventory: onUpdateInventory,
        onLogout: onLogout,
      ),
      _NurserySection.inventory => _InventoryManagementPage(
        listings: state.myInventory,
        isLoaded: state.myInventoryLoaded,
        isBusy: state.isBusy,
        onBack: onInventoryBack,
        onAdd: () => onEditInventory(null),
      ),
    };
    return RefreshIndicator(onRefresh: onRefresh, child: content);
  }
}

class _NurseryHomeTab extends StatelessWidget {
  const _NurseryHomeTab({
    required this.dashboard,
    required this.onViewRequests,
    required this.onOpenRequest,
  });

  final NurseryDashboard dashboard;
  final VoidCallback onViewRequests;
  final ValueChanged<String> onOpenRequest;

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      children: <Widget>[
        AppContentFrame(
          maxWidth: 640,
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.xxl,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              _WelcomeHeader(nurseryName: dashboard.nurseryName),
              const SizedBox(height: AppSpacing.lg),
              Row(
                children: <Widget>[
                  Expanded(
                    child: _NurseryMetricCard(
                      label: 'Open requests',
                      value: dashboard.openRequestCount,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: _NurseryMetricCard(
                      label: 'In transit',
                      value: dashboard.inTransitRequestCount,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),
              _ActivityHeading(onViewAll: onViewRequests),
              const SizedBox(height: AppSpacing.md),
              if (dashboard.recentActivity.isEmpty)
                const _EmptyBand(text: 'No recent activity yet.')
              else
                ...dashboard.recentActivity.map(
                  (activity) => _ActivityCard(
                    activity: activity,
                    onTap: () => onOpenRequest(activity.id),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _WelcomeHeader extends StatelessWidget {
  const _WelcomeHeader({required this.nurseryName});

  final String nurseryName;

  @override
  Widget build(BuildContext context) {
    final initial = nurseryName.trim().isEmpty ? 'N' : nurseryName.trim()[0];
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'Welcome back',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(color: AppColors.textMuted),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                nurseryName,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
        Container(
          width: 54,
          height: 54,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: AppColors.outlineWarm,
            shape: BoxShape.circle,
          ),
          child: Text(
            initial.toUpperCase(),
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: AppColors.textMuted,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }
}

class _NurseryMetricCard extends StatelessWidget {
  const _NurseryMetricCard({required this.label, required this.value});

  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 126),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.outlineWarm),
        borderRadius: BorderRadius.circular(AppRadii.lg + 6),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            label,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(color: AppColors.textMuted),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            '$value',
            style: Theme.of(context).textTheme.displaySmall?.copyWith(
              color: AppColors.textMuted,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}

class _ActivityHeading extends StatelessWidget {
  const _ActivityHeading({required this.onViewAll});

  final VoidCallback onViewAll;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: Text(
            'Recent activity',
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
          ),
        ),
        TextButton(onPressed: onViewAll, child: const Text('View all')),
      ],
    );
  }
}

class _ActivityCard extends StatelessWidget {
  const _ActivityCard({required this.activity, required this.onTap});

  final NurseryDashboardActivity activity;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final status = _activityStatus(activity.status);
    final title = activity.specification?.isNotEmpty ?? false
        ? '${activity.plantName} — ${activity.specification}'
        : activity.plantName;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadii.lg + 6),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadii.lg + 6),
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.outlineWarm),
              borderRadius: BorderRadius.circular(AppRadii.lg + 6),
            ),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Row(
                        children: <Widget>[
                          Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              color: status.color,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Text(
                              status.label,
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(color: AppColors.textMuted),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: AppColors.textMuted),
              ],
            ),
          ),
        ),
      ),
    );
  }

  _ActivityStatus _activityStatus(StockRequestStatus requestStatus) {
    return switch (requestStatus) {
      StockRequestStatus.newRequest => const _ActivityStatus(
        'Request received',
        AppColors.operatorAction,
      ),
      StockRequestStatus.partiallyMatched => const _ActivityStatus(
        'Partial matched',
        AppColors.warning,
      ),
      StockRequestStatus.matched => const _ActivityStatus(
        'Matched',
        AppColors.warning,
      ),
      StockRequestStatus.awaitingCollection => const _ActivityStatus(
        'Awaiting collection',
        AppColors.warning,
      ),
      StockRequestStatus.inTransit || StockRequestStatus.dispatched =>
        const _ActivityStatus('In transit', AppColors.seed),
      StockRequestStatus.deliveredPendingConfirmation => const _ActivityStatus(
        'Confirm delivery',
        AppColors.operatorAction,
      ),
      StockRequestStatus.completed => const _ActivityStatus(
        'Delivered',
        AppColors.success,
      ),
      StockRequestStatus.issueReported => const _ActivityStatus(
        'Issue reported',
        AppColors.danger,
      ),
      StockRequestStatus.cancelled => const _ActivityStatus(
        'Cancelled',
        AppColors.danger,
      ),
      StockRequestStatus.unknown => const _ActivityStatus(
        'Update available',
        AppColors.textMuted,
      ),
    };
  }
}

class _ActivityStatus {
  const _ActivityStatus(this.label, this.color);

  final String label;
  final Color color;
}

class _NetworkCatalogueTab extends StatelessWidget {
  const _NetworkCatalogueTab({
    required this.listings,
    required this.searchController,
    required this.searchQuery,
    required this.selectedCategory,
    required this.selectedFilterCategories,
    required this.availableOnly,
    required this.useGrid,
    required this.isLoaded,
    required this.hasNext,
    required this.isLoadingMore,
    required this.onOpenListing,
    required this.onSearchChanged,
    required this.onCategoryChanged,
    required this.onViewChanged,
    required this.onBack,
    required this.onShowFilters,
    required this.onLoadMore,
  });

  final List<PlantListing> listings;
  final TextEditingController searchController;
  final String searchQuery;
  final PlantCategory selectedCategory;
  final Set<PlantCategory> selectedFilterCategories;
  final bool availableOnly;
  final bool useGrid;
  final bool isLoaded;
  final bool hasNext;
  final bool isLoadingMore;
  final ValueChanged<PlantListing> onOpenListing;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<PlantCategory> onCategoryChanged;
  final ValueChanged<bool> onViewChanged;
  final VoidCallback onBack;
  final VoidCallback onShowFilters;
  final VoidCallback onLoadMore;

  @override
  Widget build(BuildContext context) {
    final query = searchQuery.trim().toLowerCase();
    final matches = listings.where((listing) {
      final matchesQuery =
          query.isEmpty ||
          listing.plantName.toLowerCase().contains(query) ||
          listing.category.label.toLowerCase().contains(query) ||
          (listing.specification?.toLowerCase().contains(query) ?? false);
      final matchesCategory = selectedFilterCategories.isNotEmpty
          ? selectedFilterCategories.contains(listing.category)
          : selectedCategory == PlantCategory.all ||
                listing.category == selectedCategory;
      final matchesAvailability =
          !availableOnly || listing.availableQuantity > 0;
      return matchesQuery && matchesCategory && matchesAvailability;
    }).toList();
    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        if (notification.metrics.pixels >=
                notification.metrics.maxScrollExtent - 240 &&
            hasNext &&
            !isLoadingMore &&
            isLoaded) {
          onLoadMore();
        }
        return false;
      },
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: <Widget>[
          AppContentFrame(
            maxWidth: 640,
            padding: EdgeInsets.zero,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                _CatalogueTopBar(onBack: onBack, onShowFilters: onShowFilters),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.md,
                    AppSpacing.lg,
                    AppSpacing.xxl,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      TextField(
                        controller: searchController,
                        onChanged: onSearchChanged,
                        decoration: InputDecoration(
                          hintText: 'Search plant or category',
                          prefixIcon: const Icon(Icons.search),
                          fillColor: Colors.white,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(
                              AppRadii.lg + 8,
                            ),
                            borderSide: const BorderSide(
                              color: AppColors.outlineWarm,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      _CategoryChips(
                        selected: selectedCategory,
                        onChanged: onCategoryChanged,
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Row(
                        children: <Widget>[
                          const Expanded(
                            child: Text(
                              'Widely available in the network',
                              style: TextStyle(
                                color: AppColors.textMuted,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          IconButton(
                            tooltip: 'Grid view',
                            onPressed: () => onViewChanged(true),
                            icon: Icon(
                              Icons.grid_view_rounded,
                              color: useGrid
                                  ? AppColors.authPrimary
                                  : AppColors.textMuted,
                            ),
                          ),
                          IconButton(
                            tooltip: 'List view',
                            onPressed: () => onViewChanged(false),
                            icon: Icon(
                              Icons.list_rounded,
                              color: !useGrid
                                  ? AppColors.authPrimary
                                  : AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                      if (!isLoaded)
                        const Center(child: CircularProgressIndicator())
                      else if (matches.isEmpty)
                        const _EmptyBand(text: 'No matching network stock yet.')
                      else if (useGrid)
                        _NetworkGrid(
                          listings: matches,
                          onOpenListing: onOpenListing,
                        )
                      else
                        ...matches.map(
                          (listing) => _NetworkListRow(
                            listing: listing,
                            onTap: () => onOpenListing(listing),
                          ),
                        ),
                      if (isLoadingMore) ...const <Widget>[
                        SizedBox(height: AppSpacing.lg),
                        Center(child: CircularProgressIndicator()),
                      ],
                      if (isLoaded && !hasNext && matches.isNotEmpty)
                        const Padding(
                          padding: EdgeInsets.only(top: AppSpacing.lg),
                          child: Center(
                            child: Text(
                              'All network stock loaded',
                              style: TextStyle(color: AppColors.textMuted),
                            ),
                          ),
                        ),
                    ],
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

class _CatalogueTopBar extends StatelessWidget {
  const _CatalogueTopBar({required this.onBack, required this.onShowFilters});

  final VoidCallback onBack;
  final VoidCallback onShowFilters;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 58,
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: AppColors.outlineWarm)),
      ),
      child: Row(
        children: <Widget>[
          const SizedBox(width: AppSpacing.xs),
          IconButton(
            onPressed: onBack,
            icon: const Icon(Icons.chevron_left_rounded),
          ),
          Expanded(
            child: Text(
              'Browse',
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
            ),
          ),
          IconButton(
            onPressed: onShowFilters,
            icon: const Icon(Icons.filter_alt_outlined),
          ),
          const SizedBox(width: AppSpacing.xs),
        ],
      ),
    );
  }
}

class _CategoryChips extends StatelessWidget {
  const _CategoryChips({required this.selected, required this.onChanged});

  final PlantCategory selected;
  final ValueChanged<PlantCategory> onChanged;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: PlantCategory.browseChips.map((category) {
          final isSelected = selected == category;
          return Padding(
            padding: const EdgeInsetsDirectional.only(end: AppSpacing.xs),
            child: ChoiceChip(
              selected: isSelected,
              showCheckmark: false,
              label: Text(category.label),
              selectedColor: AppColors.authPrimary,
              backgroundColor: Colors.white,
              labelStyle: TextStyle(
                color: isSelected ? Colors.white : AppColors.authPrimary,
                fontWeight: FontWeight.w800,
              ),
              onSelected: (_) => onChanged(category),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _NetworkGrid extends StatelessWidget {
  const _NetworkGrid({required this.listings, required this.onOpenListing});

  final List<PlantListing> listings;
  final ValueChanged<PlantListing> onOpenListing;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: listings.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: AppSpacing.md,
        crossAxisSpacing: AppSpacing.md,
        childAspectRatio: 0.82,
      ),
      itemBuilder: (context, index) {
        final listing = listings[index];
        return _NetworkGridCard(
          listing: listing,
          onTap: () => onOpenListing(listing),
        );
      },
    );
  }
}

class _NetworkGridCard extends StatelessWidget {
  const _NetworkGridCard({required this.listing, required this.onTap});

  final PlantListing listing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final imageUrl = _primaryListingImage(listing);
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(AppRadii.lg + 4),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadii.lg + 4),
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.sm),
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.outlineWarm),
            borderRadius: BorderRadius.circular(AppRadii.lg + 4),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadii.md),
                  child: SizedBox.expand(child: _NetworkImage(url: imageUrl)),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                listing.plantName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: AppColors.authPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                listing.category.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textMuted,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  Expanded(
                    child: Text(
                      listing.specification ?? listing.category.label,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textMuted,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  const _AvailabilityPill(text: 'Available'),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NetworkListRow extends StatelessWidget {
  const _NetworkListRow({required this.listing, required this.onTap});

  final PlantListing listing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final imageUrl = _primaryListingImage(listing);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: _StockListTile(
        onTap: onTap,
        leading: _ImageThumb(url: imageUrl),
        title: listing.plantName,
        subtitle: Text(
          '${listing.specification ?? listing.category.label} · network',
        ),
        trailing: const _AvailabilityPill(text: 'Available'),
      ),
    );
  }
}

String? _primaryListingImage(PlantListing listing) {
  if (listing.photoUrls.isNotEmpty) {
    return listing.photoUrls.first;
  }
  return listing.photoUrl;
}

class _AvailabilityPill extends StatelessWidget {
  const _AvailabilityPill({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.surfaceWarm,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w800,
          color: AppColors.authPrimary,
        ),
      ),
    );
  }
}

class _SkeletonLine extends StatelessWidget {
  const _SkeletonLine({required this.widthFactor});

  final double widthFactor;

  @override
  Widget build(BuildContext context) {
    return FractionallySizedBox(
      alignment: AlignmentDirectional.centerStart,
      widthFactor: widthFactor,
      child: Container(
        height: 8,
        decoration: BoxDecoration(
          color: AppColors.outlineWarm,
          borderRadius: BorderRadius.circular(999),
        ),
      ),
    );
  }
}

class _NetworkImage extends ConsumerWidget {
  const _NetworkImage({this.url});

  final String? url;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final imageUrl = url;
    final accessToken = ref.watch(accessTokenHolderProvider).accessToken;
    final headers = accessToken == null
        ? null
        : <String, String>{'Authorization': 'Bearer $accessToken'};
    if (imageUrl == null) {
      return const _NetworkImagePlaceholder();
    }
    return Image.network(
      imageUrl,
      fit: BoxFit.cover,
      headers: headers,
      errorBuilder: (context, error, stackTrace) =>
          const _NetworkImagePlaceholder(),
    );
  }
}

class _NetworkImagePlaceholder extends StatelessWidget {
  const _NetworkImagePlaceholder();

  @override
  Widget build(BuildContext context) {
    return Container(color: AppColors.outlineWarm);
  }
}

class _NetworkPlantDetailPage extends StatelessWidget {
  const _NetworkPlantDetailPage({
    required this.listing,
    required this.isBusy,
    required this.onBack,
    required this.onRequest,
  });

  final PlantListing listing;
  final bool isBusy;
  final VoidCallback onBack;
  final VoidCallback onRequest;

  @override
  Widget build(BuildContext context) {
    final price = listing.wholesalePriceAed;
    final images = listing.photoUrls.isEmpty
        ? <String?>[listing.photoUrl]
        : listing.photoUrls.cast<String?>();
    return Column(
      children: <Widget>[
        Expanded(
          child: ListView(
            padding: EdgeInsets.zero,
            children: <Widget>[
              SizedBox(
                height: 310,
                child: Stack(
                  children: <Widget>[
                    PageView.builder(
                      itemCount: images.length,
                      itemBuilder: (context, index) =>
                          _NetworkImage(url: images[index]),
                    ),
                    PositionedDirectional(
                      top: AppSpacing.lg,
                      start: AppSpacing.lg,
                      child: _CircleIconButton(
                        icon: Icons.chevron_left_rounded,
                        onTap: onBack,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                color: Colors.white,
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                listing.plantName,
                                style: Theme.of(context).textTheme.headlineSmall
                                    ?.copyWith(fontWeight: FontWeight.w800),
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              Text(
                                listing.specification ?? listing.category.label,
                                style: const TextStyle(
                                  color: AppColors.textMuted,
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (price != null)
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: <Widget>[
                              Text(
                                'AED ${price.round()}',
                                style: Theme.of(context).textTheme.titleLarge
                                    ?.copyWith(fontWeight: FontWeight.w800),
                              ),
                              const Text(
                                'network price',
                                style: TextStyle(color: AppColors.textMuted),
                              ),
                            ],
                          ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Wrap(
                      spacing: AppSpacing.xs,
                      runSpacing: AppSpacing.xs,
                      children: <Widget>[
                        _SoftChip(text: listing.specification ?? '60cm pot'),
                        _SoftChip(text: listing.category.label),
                        const _SoftChip(text: 'Dubai · Abu Dhabi'),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceWarm,
                        border: Border.all(color: AppColors.outlineWarm),
                        borderRadius: BorderRadius.circular(AppRadii.lg + 4),
                      ),
                      child: const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            'Network availability',
                            style: TextStyle(color: AppColors.textMuted),
                          ),
                          SizedBox(height: AppSpacing.xs),
                          Text(
                            'Available',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: AppColors.authPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Text(
                      'DESCRIPTION',
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: AppColors.textMuted,
                        letterSpacing: 1,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    if (listing.notes?.isNotEmpty ?? false)
                      Text(
                        listing.notes!,
                        style: const TextStyle(color: AppColors.textMuted),
                      )
                    else ...const <Widget>[
                      _SkeletonLine(widthFactor: 1),
                      SizedBox(height: AppSpacing.xs),
                      _SkeletonLine(widthFactor: 0.88),
                      SizedBox(height: AppSpacing.xs),
                      _SkeletonLine(widthFactor: 0.62),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
        Container(
          color: Colors.white,
          padding: const EdgeInsets.all(AppSpacing.md),
          child: SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: isBusy ? null : onRequest,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.authPrimary,
                foregroundColor: Colors.white,
                shape: const StadiumBorder(),
                minimumSize: const Size.fromHeight(48),
              ),
              child: const Text('Request this stock'),
            ),
          ),
        ),
      ],
    );
  }
}

class _CircleIconButton extends StatelessWidget {
  const _CircleIconButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 52,
          height: 52,
          child: Icon(icon, color: AppColors.authPrimary),
        ),
      ),
    );
  }
}

class _SoftChip extends StatelessWidget {
  const _SoftChip({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: AppColors.surfaceWarm,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(text, style: const TextStyle(fontWeight: FontWeight.w700)),
    );
  }
}

class _ListingRequestSheet extends ConsumerStatefulWidget {
  const _ListingRequestSheet({required this.listing});

  final PlantListing listing;

  @override
  ConsumerState<_ListingRequestSheet> createState() =>
      _ListingRequestSheetState();
}

class _ListingRequestSheetState extends ConsumerState<_ListingRequestSheet> {
  final _formKey = GlobalKey<FormState>();
  final _quantityController = TextEditingController(text: '4');
  late DateTime _requiredBy;
  late final TextEditingController _requiredByController;
  final _notesController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _requiredBy = DateTime.now().add(const Duration(days: 9));
    _requiredByController = TextEditingController(
      text: _shortDate(_requiredBy),
    );
  }

  @override
  void dispose() {
    _quantityController.dispose();
    _requiredByController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final listing = widget.listing;
    final isBusy = ref.watch(stockExchangeViewModelProvider).isBusy;
    return SafeArea(
      top: false,
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadii.lg + 18),
          ),
        ),
        padding: EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.sm,
          AppSpacing.lg,
          MediaQuery.viewInsetsOf(context).bottom + AppSpacing.lg,
        ),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Center(
                child: Container(
                  width: 54,
                  height: 5,
                  decoration: BoxDecoration(
                    color: AppColors.outlineWarm,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      'Request stock',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: AppColors.textMuted,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              Text(
                '${listing.plantName} · ${listing.specification ?? listing.category.label}',
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: AppSpacing.lg),
              Row(
                children: <Widget>[
                  Expanded(
                    child: _Field(
                      controller: _quantityController,
                      label: 'Quantity',
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: _Field(
                      controller: _requiredByController,
                      label: 'Required by',
                      readOnly: true,
                      onTap: _pickRequiredByDate,
                    ),
                  ),
                ],
              ),
              _Field(
                controller: _notesController,
                label: 'Notes',
                required: false,
                minLines: 3,
              ),
              const SizedBox(height: AppSpacing.md),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: isBusy ? null : _submit,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.authPrimary,
                    foregroundColor: Colors.white,
                    shape: const StadiumBorder(),
                    minimumSize: const Size.fromHeight(52),
                  ),
                  child: Text(isBusy ? 'Submitting...' : 'Submit request'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    final listing = widget.listing;
    final success = await ref
        .read(stockExchangeViewModelProvider.notifier)
        .createStockRequest(
          plantName: listing.plantName,
          category: listing.category,
          specification: listing.specification,
          quantity: int.parse(_quantityController.text.trim()),
          requiredBy: _requiredBy,
          notes: _emptyToNull(_notesController.text),
        );
    if (success && mounted) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _pickRequiredByDate() async {
    final tomorrow = _tomorrowDate();
    final selected = await showDatePicker(
      context: context,
      initialDate: _requiredBy.isBefore(tomorrow) ? tomorrow : _requiredBy,
      firstDate: tomorrow,
      lastDate: tomorrow.add(const Duration(days: 365)),
    );
    if (selected == null || !mounted) {
      return;
    }
    setState(() {
      _requiredBy = selected;
      _requiredByController.text = _shortDate(selected);
    });
  }

  String? _emptyToNull(String value) {
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }
}

class _RequestSubmittedPage extends StatelessWidget {
  const _RequestSubmittedPage({
    required this.request,
    required this.onTrackRequest,
    required this.onBackHome,
  });

  final StockRequest request;
  final VoidCallback onTrackRequest;
  final VoidCallback onBackHome;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          children: <Widget>[
            const Spacer(flex: 2),
            Container(
              width: 96,
              height: 96,
              decoration: const BoxDecoration(
                color: AppColors.success,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check, color: Colors.white, size: 48),
            ),
            const SizedBox(height: AppSpacing.xl),
            Text(
              'Request submitted',
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: AppSpacing.md),
            const Text(
              "We'll locate stock in the network and update you when it's matched.",
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textMuted, fontSize: 16),
            ),
            const SizedBox(height: AppSpacing.lg),
            _SoftChip(text: _shortRequestId(request.id)),
            const SizedBox(height: AppSpacing.xl),
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.outlineWarm),
                borderRadius: BorderRadius.circular(AppRadii.lg + 6),
              ),
              child: Row(
                children: <Widget>[
                  const Expanded(
                    child: Text(
                      'Required by',
                      style: TextStyle(color: AppColors.textMuted),
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: <Widget>[
                      Text(
                        '${request.plantName} × ${request.quantity}',
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        request.requiredBy == null
                            ? 'Thu, 4 Jun'
                            : _shortDate(request.requiredBy!),
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Spacer(flex: 3),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: onTrackRequest,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.authPrimary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadii.lg + 8),
                  ),
                  minimumSize: const Size.fromHeight(52),
                ),
                child: const Text('Track this request'),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            SizedBox(
              width: double.infinity,
              child: TextButton(
                onPressed: onBackHome,
                child: const Text('Back to home'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String _shortDate(DateTime date) {
  const months = <String>[
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  const weekdays = <String>['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  return '${weekdays[date.weekday - 1]}, ${date.day} ${months[date.month - 1]}';
}

DateTime _todayDate() {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day);
}

DateTime _tomorrowDate() => _todayDate().add(const Duration(days: 1));

bool _isFutureRequestDate(DateTime date) {
  final selectedDate = DateTime(date.year, date.month, date.day);
  return selectedDate.isAfter(_todayDate());
}

class _RequestsTab extends StatelessWidget {
  const _RequestsTab({
    required this.requests,
    required this.isLoaded,
    required this.onRequestStock,
    required this.onOpenRequest,
  });

  final List<StockRequest> requests;
  final bool isLoaded;
  final VoidCallback onRequestStock;
  final ValueChanged<String> onOpenRequest;

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: <Widget>[
        AppContentFrame(
          maxWidth: 640,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              _TabTitle(
                title: 'Requests',
                subtitle:
                    'Follow the sourcing requests raised by your nursery.',
                action: FilledButton.icon(
                  onPressed: onRequestStock,
                  icon: const Icon(Icons.add),
                  label: const Text('New request'),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              if (!isLoaded)
                const Center(child: CircularProgressIndicator())
              else if (requests.isEmpty)
                const _EmptyBand(text: 'No stock requests yet.')
              else
                ...requests.map(
                  (request) => _RequestTile(
                    request,
                    onTap: () => onOpenRequest(request.id),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ActivityInbox extends StatelessWidget {
  const _ActivityInbox({
    required this.activity,
    required this.onViewRequests,
    required this.onOpenRequest,
  });

  final List<NurseryDashboardActivity> activity;
  final VoidCallback onViewRequests;
  final ValueChanged<String> onOpenRequest;

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: <Widget>[
        AppContentFrame(
          maxWidth: 640,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const _TabTitle(
                title: 'Inbox',
                subtitle: 'Your latest sourcing and delivery updates.',
              ),
              const SizedBox(height: AppSpacing.lg),
              if (activity.isEmpty)
                const _EmptyBand(text: 'No updates yet.')
              else
                ...activity.map(
                  (item) => _ActivityCard(
                    activity: item,
                    onTap: () => onOpenRequest(item.id),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ProfileTab extends StatelessWidget {
  const _ProfileTab({
    required this.nurseryName,
    required this.onUpdateInventory,
    required this.onLogout,
  });

  final String nurseryName;
  final VoidCallback onUpdateInventory;
  final Future<void> Function()? onLogout;

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      children: <Widget>[
        AppContentFrame(
          maxWidth: 640,
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.xxl,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              _ProfileHero(nurseryName: nurseryName),
              const SizedBox(height: AppSpacing.xl),
              const _ProfileSectionLabel('WORKSPACE'),
              const SizedBox(height: AppSpacing.sm),
              _ProfileInventoryCard(onTap: onUpdateInventory),
              const SizedBox(height: AppSpacing.md),
              const _ProfileTipCard(),
              if (onLogout != null) ...<Widget>[
                const SizedBox(height: AppSpacing.xl),
                const _ProfileSectionLabel('ACCOUNT'),
                const SizedBox(height: AppSpacing.sm),
                _ProfileAccountCard(onLogout: onLogout!),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _ProfileHero extends StatelessWidget {
  const _ProfileHero({required this.nurseryName});

  final String nurseryName;

  @override
  Widget build(BuildContext context) {
    final initial = nurseryName.trim().isEmpty ? 'N' : nurseryName.trim()[0];
    final textTheme = Theme.of(context).textTheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: <Color>[AppColors.seed, AppColors.authPrimary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppRadii.lg + 8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 54,
                height: 54,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: Colors.white24,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  initial.toUpperCase(),
                  style: textTheme.headlineSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'NURSERY PROFILE',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.1,
                      ),
                    ),
                    SizedBox(height: AppSpacing.xxs),
                    Text(
                      'Your GreenWarriors workspace',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.account_circle_outlined, color: Colors.white70),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            nurseryName,
            style: textTheme.headlineSmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          const Text(
            'Keep your stock fresh and ready for sourcing requests.',
            style: TextStyle(color: Colors.white70, height: 1.35),
          ),
        ],
      ),
    );
  }
}

class _ProfileSectionLabel extends StatelessWidget {
  const _ProfileSectionLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: Theme.of(context).textTheme.labelLarge?.copyWith(
        color: AppColors.textMuted,
        fontWeight: FontWeight.w800,
        letterSpacing: 1.1,
      ),
    );
  }
}

class _ProfileInventoryCard extends StatelessWidget {
  const _ProfileInventoryCard({required this.onTap});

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
          width: double.infinity,
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.outlineWarm),
            borderRadius: BorderRadius.circular(AppRadii.lg + 4),
          ),
          child: const Row(
            children: <Widget>[
              _ProfileInventoryIcon(),
              SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Manage inventory',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                    SizedBox(height: AppSpacing.xxs),
                    Text(
                      'Add listings, set quantities, and keep stock up to date.',
                      style: TextStyle(color: AppColors.textMuted, height: 1.3),
                    ),
                  ],
                ),
              ),
              SizedBox(width: AppSpacing.sm),
              Icon(Icons.arrow_forward_ios, size: 16),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileInventoryIcon extends StatelessWidget {
  const _ProfileInventoryIcon();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 46,
      height: 46,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.seed.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppRadii.md + 4),
      ),
      child: const Icon(Icons.eco_outlined, color: AppColors.seed),
    );
  }
}

class _ProfileTipCard extends StatelessWidget {
  const _ProfileTipCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: _wireNote,
        border: Border.all(color: AppColors.outlineWarm),
        borderRadius: BorderRadius.circular(AppRadii.lg + 4),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(Icons.lightbulb_outline, color: AppColors.warning),
          SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Keep your listings current',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
                SizedBox(height: AppSpacing.xxs),
                Text(
                  'Accurate quantities help other nurseries find the right stock faster.',
                  style: TextStyle(color: AppColors.textMuted, height: 1.3),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileAccountCard extends StatelessWidget {
  const _ProfileAccountCard({required this.onLogout});

  final Future<void> Function() onLogout;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.outlineWarm),
        borderRadius: BorderRadius.circular(AppRadii.lg + 4),
      ),
      child: Column(
        children: <Widget>[
          const ListTile(
            leading: Icon(Icons.shield_outlined, color: AppColors.seed),
            title: Text(
              'Signed-in account',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
            subtitle: Text('Your session is secured on this device.'),
          ),
          const Divider(height: 1, color: AppColors.outlineWarm),
          InkWell(
            onTap: onLogout,
            borderRadius: const BorderRadius.vertical(
              bottom: Radius.circular(AppRadii.lg + 4),
            ),
            child: const Padding(
              padding: EdgeInsets.all(AppSpacing.md),
              child: Row(
                children: <Widget>[
                  Icon(Icons.logout, color: AppColors.danger),
                  SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Text(
                      'Log out',
                      style: TextStyle(
                        color: AppColors.danger,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  Icon(
                    Icons.arrow_forward_ios,
                    color: AppColors.textMuted,
                    size: 16,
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

class _InventoryManagementPage extends ConsumerStatefulWidget {
  const _InventoryManagementPage({
    required this.listings,
    required this.isLoaded,
    required this.isBusy,
    required this.onBack,
    required this.onAdd,
  });

  final List<PlantListing> listings;
  final bool isLoaded;
  final bool isBusy;
  final VoidCallback onBack;
  final VoidCallback onAdd;

  @override
  ConsumerState<_InventoryManagementPage> createState() =>
      _InventoryManagementPageState();
}

class _InventoryManagementPageState
    extends ConsumerState<_InventoryManagementPage> {
  final Map<String, int> _quantities = <String, int>{};

  @override
  void initState() {
    super.initState();
    _syncQuantities();
  }

  @override
  void didUpdateWidget(covariant _InventoryManagementPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncQuantities();
  }

  void _syncQuantities() {
    for (final listing in widget.listings) {
      _quantities.putIfAbsent(listing.id, () => listing.availableQuantity);
    }
    _quantities.removeWhere(
      (id, _) => widget.listings.every((listing) => listing.id != id),
    );
  }

  @override
  Widget build(BuildContext context) {
    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        final state = ref.read(stockExchangeViewModelProvider);
        if (notification.metrics.pixels >=
                notification.metrics.maxScrollExtent - 220 &&
            state.myInventoryHasNext &&
            !state.myInventoryLoadingMore &&
            state.myInventoryLoaded) {
          ref
              .read(stockExchangeViewModelProvider.notifier)
              .loadMyInventory(loadMore: true);
        }
        return false;
      },
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: <Widget>[
          AppContentFrame(
            maxWidth: 640,
            padding: EdgeInsets.zero,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                _InventoryTopBar(
                  isBusy: widget.isBusy,
                  onBack: widget.onBack,
                  onAdd: widget.onAdd,
                  onSave: _save,
                ),
                Container(
                  width: double.infinity,
                  color: _wireNote,
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    18,
                    AppSpacing.lg,
                    20,
                  ),
                  child: const Text(
                    'Last updated 18 days ago. Update soon to keep your verified-supplier status.',
                    style: TextStyle(
                      color: _wireMuted,
                      fontSize: 16,
                      height: 1.22,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                if (!widget.isLoaded)
                  const Padding(
                    padding: EdgeInsets.all(AppSpacing.xl),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (widget.listings.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: _EmptyBand(
                      text: 'No inventory yet. Add your first listing.',
                    ),
                  )
                else
                  ...widget.listings.map(
                    (listing) => _InventoryQuantityRow(
                      listing: listing,
                      quantity:
                          _quantities[listing.id] ?? listing.availableQuantity,
                      onChanged: (quantity) {
                        setState(() => _quantities[listing.id] = quantity);
                      },
                    ),
                  ),
                if (ref
                    .watch(stockExchangeViewModelProvider)
                    .myInventoryLoadingMore)
                  const Padding(
                    padding: EdgeInsets.all(AppSpacing.lg),
                    child: Center(child: CircularProgressIndicator()),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _save() async {
    final success = await ref
        .read(stockExchangeViewModelProvider.notifier)
        .updateInventoryQuantities(_quantities);
    if (success && mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Stock updated')));
    }
  }
}

class _InventoryTopBar extends StatelessWidget {
  const _InventoryTopBar({
    required this.isBusy,
    required this.onBack,
    required this.onAdd,
    required this.onSave,
  });

  final bool isBusy;
  final VoidCallback onBack;
  final VoidCallback onAdd;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 74,
      decoration: const BoxDecoration(
        color: _wireWhite,
        border: Border(bottom: BorderSide(color: _wireBorder)),
      ),
      child: Row(
        children: <Widget>[
          const SizedBox(width: AppSpacing.xs),
          IconButton(
            onPressed: onBack,
            iconSize: 24,
            icon: const Icon(Icons.chevron_left_rounded, color: _wireText),
          ),
          const Expanded(
            child: Text(
              'Update stock',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.w800,
                color: _wireText,
              ),
            ),
          ),
          IconButton(
            tooltip: 'Add listing',
            onPressed: isBusy ? null : onAdd,
            iconSize: 20,
            icon: const Icon(Icons.add, color: _wireText),
          ),
          TextButton(
            onPressed: isBusy ? null : onSave,
            style: TextButton.styleFrom(foregroundColor: _wireTeal),
            child: Text(
              isBusy ? 'Saving' : 'Save',
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
        ],
      ),
    );
  }
}

class _InventoryQuantityRow extends StatelessWidget {
  const _InventoryQuantityRow({
    required this.listing,
    required this.quantity,
    required this.onChanged,
  });

  final PlantListing listing;
  final int quantity;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
      decoration: const BoxDecoration(
        color: _wireWhite,
        border: Border(bottom: BorderSide(color: _wireBorder)),
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  listing.plantName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: _wireText,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  listing.specification ?? listing.category.label,
                  style: const TextStyle(
                    color: _wireMuted,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (listing.approvalStatus !=
                    PlantListingApprovalStatus.approved) ...<Widget>[
                  const SizedBox(height: AppSpacing.xs),
                  _ApprovalStatusPill(status: listing.approvalStatus),
                ],
              ],
            ),
          ),
          const SizedBox(width: 10),
          _QuantityStepper(quantity: quantity, onChanged: onChanged),
        ],
      ),
    );
  }
}

class _QuantityStepper extends StatefulWidget {
  const _QuantityStepper({required this.quantity, required this.onChanged});

  final int quantity;
  final ValueChanged<int> onChanged;

  @override
  State<_QuantityStepper> createState() => _QuantityStepperState();
}

class _QuantityStepperState extends State<_QuantityStepper> {
  late final TextEditingController _controller;
  late final FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.quantity.toString());
    _focusNode = FocusNode()..addListener(_handleFocusChange);
  }

  @override
  void didUpdateWidget(covariant _QuantityStepper oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.quantity != oldWidget.quantity &&
        !_focusNode.hasFocus &&
        _controller.text != widget.quantity.toString()) {
      _controller.text = widget.quantity.toString();
    }
  }

  @override
  void dispose() {
    _focusNode
      ..removeListener(_handleFocusChange)
      ..dispose();
    _controller.dispose();
    super.dispose();
  }

  void _handleFocusChange() {
    if (!_focusNode.hasFocus && _controller.text.trim().isEmpty) {
      _setQuantity(0);
    }
  }

  void _setQuantity(int value) {
    final normalized = value < 0 ? 0 : value;
    if (_controller.text != normalized.toString()) {
      _controller.text = normalized.toString();
      _controller.selection = TextSelection.collapsed(
        offset: _controller.text.length,
      );
    }
    widget.onChanged(normalized);
  }

  void _handleTextChanged(String value) {
    if (value.trim().isEmpty) {
      return;
    }
    final parsed = int.tryParse(value);
    if (parsed != null) {
      widget.onChanged(parsed);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      width: 124,
      decoration: BoxDecoration(
        color: _wireWhite,
        border: Border.all(color: _wireBorder, width: 1.4),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: <Widget>[
          _StepperButton(
            icon: Icons.remove,
            onPressed: widget.quantity <= 0
                ? null
                : () => _setQuantity(widget.quantity - 1),
          ),
          Expanded(
            child: TextField(
              controller: _controller,
              focusNode: _focusNode,
              textAlign: TextAlign.center,
              keyboardType: TextInputType.number,
              inputFormatters: <TextInputFormatter>[
                FilteringTextInputFormatter.digitsOnly,
              ],
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: _wireText,
              ),
              decoration: const InputDecoration(
                isDense: true,
                filled: true,
                fillColor: _wireWhite,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(vertical: 12),
              ),
              onChanged: _handleTextChanged,
              onSubmitted: (value) {
                _setQuantity(int.tryParse(value) ?? 0);
              },
            ),
          ),
          _StepperButton(
            icon: Icons.add,
            onPressed: () => _setQuantity(widget.quantity + 1),
          ),
        ],
      ),
    );
  }
}

class _StepperButton extends StatelessWidget {
  const _StepperButton({required this.icon, required this.onPressed});

  final IconData icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 36,
      height: 44,
      child: IconButton(
        onPressed: onPressed,
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints.tightFor(width: 36, height: 44),
        iconSize: 18,
        color: _wireMuted,
        disabledColor: _wireMuted.withValues(alpha: 0.35),
        icon: Icon(icon),
      ),
    );
  }
}

class _ApprovalStatusPill extends StatelessWidget {
  const _ApprovalStatusPill({required this.status});

  final PlantListingApprovalStatus status;

  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      PlantListingApprovalStatus.pendingApproval => AppColors.warning,
      PlantListingApprovalStatus.rejected => AppColors.danger,
      PlantListingApprovalStatus.approved => AppColors.success,
      PlantListingApprovalStatus.unknown => AppColors.textMuted,
    };
    return _StatusPill(text: status.label, color: color);
  }
}

class _TabTitle extends StatelessWidget {
  const _TabTitle({required this.title, required this.subtitle, this.action});

  final String title;
  final String subtitle;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                title,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                subtitle,
                style: const TextStyle(color: AppColors.textMuted),
              ),
            ],
          ),
        ),
        action ?? const SizedBox.shrink(),
      ],
    );
  }
}

class _RequestTile extends StatelessWidget {
  const _RequestTile(this.request, {required this.onTap});

  final StockRequest request;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final status = _statusText(request.status);
    return _StockListTile(
      onTap: onTap,
      leading: _ImageThumb(url: request.referencePhotoUrl),
      title: request.plantName,
      subtitle: Text('${request.quantity} plants · ${request.category.label}'),
      trailing: _StatusPill(
        text: status,
        color:
            request.status == StockRequestStatus.matched ||
                request.status == StockRequestStatus.completed
            ? AppColors.success
            : request.status == StockRequestStatus.issueReported
            ? AppColors.danger
            : AppColors.warning,
      ),
    );
  }

  String _statusText(StockRequestStatus status) {
    return switch (status) {
      StockRequestStatus.newRequest => 'New',
      StockRequestStatus.partiallyMatched => 'Partial matched',
      StockRequestStatus.matched => 'Matched',
      StockRequestStatus.awaitingCollection => 'Awaiting driver',
      StockRequestStatus.inTransit => 'In transit',
      StockRequestStatus.deliveredPendingConfirmation => 'Confirm',
      StockRequestStatus.dispatched => 'Dispatch',
      StockRequestStatus.completed => 'Done',
      StockRequestStatus.issueReported => 'Issue',
      StockRequestStatus.cancelled => 'Cancelled',
      StockRequestStatus.unknown => 'Review',
    };
  }
}

class _RequestStatusPage extends StatelessWidget {
  const _RequestStatusPage({
    required this.request,
    required this.isBusy,
    required this.onBack,
    required this.onConfirm,
    required this.onReportIssue,
  });

  final StockRequest request;
  final bool isBusy;
  final VoidCallback onBack;
  final Future<bool> Function() onConfirm;
  final Future<bool> Function(String notes) onReportIssue;

  @override
  Widget build(BuildContext context) {
    final steps = request.events.isEmpty
        ? _fallbackRequestEvents(request)
        : request.events;
    final showNurseryAction =
        request.status == StockRequestStatus.deliveredPendingConfirmation ||
        request.status == StockRequestStatus.inTransit ||
        request.status == StockRequestStatus.dispatched;

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: <Widget>[
        AppContentFrame(
          maxWidth: 640,
          padding: EdgeInsets.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              _WireTopBar(title: 'Request status', onBack: onBack),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                _shortRequestId(request.id),
                                style: const TextStyle(
                                  color: AppColors.textMuted,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              Text(
                                '${request.plantName} × ${request.quantity}',
                                style: Theme.of(context).textTheme.titleLarge
                                    ?.copyWith(fontWeight: FontWeight.w800),
                              ),
                            ],
                          ),
                        ),
                        _StatusPill(
                          text: _stockStatusLabel(request.status),
                          color: _stockStatusColor(request.status),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    ...steps.map(
                      (event) => _TimelineRow(
                        title: _eventTitle(event),
                        subtitle: _eventSubtitle(event),
                        isDone: _isEventComplete(event.type, request.status),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    const _AnonymousSourceNote(),
                    if (showNurseryAction) ...<Widget>[
                      const SizedBox(height: AppSpacing.lg),
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: FilledButton(
                              onPressed: isBusy
                                  ? null
                                  : () async {
                                      final success = await onConfirm();
                                      if (success && context.mounted) {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          const SnackBar(
                                            content: Text('Delivery confirmed'),
                                          ),
                                        );
                                      }
                                    },
                              child: Text(
                                isBusy ? 'Saving...' : 'Confirm received',
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: OutlinedButton(
                              onPressed: isBusy
                                  ? null
                                  : () => _showIssueDialog(context),
                              child: const Text('Report issue'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _showIssueDialog(BuildContext context) async {
    final controller = TextEditingController();
    final notes = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Report issue'),
        content: TextField(
          controller: controller,
          autofocus: true,
          minLines: 3,
          maxLines: 5,
          decoration: const InputDecoration(
            hintText: 'What went wrong with the delivery?',
          ),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(controller.text),
            child: const Text('Submit'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (notes == null || notes.trim().isEmpty) {
      return;
    }
    final success = await onReportIssue(notes.trim());
    if (success && context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Issue reported')));
    }
  }
}

class _WireTopBar extends StatelessWidget {
  const _WireTopBar({required this.title, required this.onBack});

  final String title;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 54,
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: AppColors.outlineWarm)),
      ),
      child: Row(
        children: <Widget>[
          IconButton(onPressed: onBack, icon: const Icon(Icons.arrow_back)),
          Expanded(
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
            ),
          ),
          const SizedBox(width: 48),
        ],
      ),
    );
  }
}

class _TimelineRow extends StatelessWidget {
  const _TimelineRow({
    required this.title,
    required this.subtitle,
    required this.isDone,
  });

  final String title;
  final String subtitle;
  final bool isDone;

  @override
  Widget build(BuildContext context) {
    final color = isDone ? AppColors.authPrimary : AppColors.outlineWarm;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Column(
            children: <Widget>[
              Container(
                width: 28,
                height: 28,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isDone ? AppColors.authPrimary : Colors.white,
                  border: Border.all(color: color, width: 2),
                ),
                child: isDone
                    ? const Icon(Icons.check, size: 15, color: Colors.white)
                    : null,
              ),
              Container(width: 2, height: 30, color: AppColors.outlineWarm),
            ],
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: isDone
                          ? AppColors.authPrimary
                          : AppColors.textMuted,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    subtitle,
                    style: const TextStyle(color: AppColors.textMuted),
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

class _AnonymousSourceNote extends StatelessWidget {
  const _AnonymousSourceNote();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.78),
        borderRadius: BorderRadius.circular(AppRadii.lg),
      ),
      child: const Text(
        'Source nursery is anonymous. GreenWarriors coordinates pickup and delivery on your behalf.',
        style: TextStyle(color: AppColors.textMuted, height: 1.35),
      ),
    );
  }
}

List<StockRequestEvent> _fallbackRequestEvents(StockRequest request) {
  return <StockRequestEvent>[
    StockRequestEvent(
      id: '${request.id}-submitted',
      type: StockRequestEventType.submitted,
      title: 'Submitted',
      description: 'Request received by GreenWarriors',
      createdAt: DateTime.now(),
    ),
    StockRequestEvent(
      id: '${request.id}-under-review',
      type: StockRequestEventType.underReview,
      title: 'Under review',
      description: 'Admin team locating stock',
      createdAt: DateTime.now(),
    ),
    StockRequestEvent(
      id: '${request.id}-stock-located',
      type: StockRequestEventType.stockLocated,
      title: 'Stock located',
      description: 'Nursery in network confirmed',
      createdAt: DateTime.now(),
    ),
    StockRequestEvent(
      id: '${request.id}-awaiting-collection',
      type: StockRequestEventType.awaitingCollection,
      title: 'Awaiting collection',
      description: 'Driver assigned shortly',
      createdAt: DateTime.now(),
    ),
    StockRequestEvent(
      id: '${request.id}-in-transit',
      type: StockRequestEventType.inTransit,
      title: 'In transit',
      description: 'Driver is on the way',
      createdAt: DateTime.now(),
    ),
    StockRequestEvent(
      id: '${request.id}-delivered',
      type: StockRequestEventType.delivered,
      title: 'Delivered',
      description: 'Waiting for confirmation',
      createdAt: DateTime.now(),
    ),
  ];
}

String _stockStatusLabel(StockRequestStatus status) {
  return switch (status) {
    StockRequestStatus.newRequest => 'In progress',
    StockRequestStatus.partiallyMatched => 'Partial matched',
    StockRequestStatus.matched => 'Matched',
    StockRequestStatus.awaitingCollection => 'Awaiting driver',
    StockRequestStatus.inTransit ||
    StockRequestStatus.dispatched => 'In transit',
    StockRequestStatus.deliveredPendingConfirmation => 'Confirm',
    StockRequestStatus.completed => 'Delivered',
    StockRequestStatus.issueReported => 'Issue',
    StockRequestStatus.cancelled => 'Cancelled',
    StockRequestStatus.unknown => 'Review',
  };
}

Color _stockStatusColor(StockRequestStatus status) {
  return switch (status) {
    StockRequestStatus.completed => AppColors.success,
    StockRequestStatus.inTransit ||
    StockRequestStatus.dispatched ||
    StockRequestStatus.deliveredPendingConfirmation => AppColors.seed,
    StockRequestStatus.issueReported ||
    StockRequestStatus.cancelled => AppColors.danger,
    _ => AppColors.warning,
  };
}

String _eventTitle(StockRequestEvent event) {
  if (event.title.trim().isNotEmpty) {
    return event.title;
  }
  return switch (event.type) {
    StockRequestEventType.submitted => 'Submitted',
    StockRequestEventType.underReview => 'Under review',
    StockRequestEventType.stockLocated => 'Stock located',
    StockRequestEventType.awaitingCollection => 'Awaiting collection',
    StockRequestEventType.inTransit => 'In transit',
    StockRequestEventType.delivered => 'Delivered',
    StockRequestEventType.completed => 'Completed',
    StockRequestEventType.issueReported => 'Issue reported',
    StockRequestEventType.unknown => 'Update',
  };
}

String _eventSubtitle(StockRequestEvent event) {
  final description = event.description;
  if (description != null && description.trim().isNotEmpty) {
    return description;
  }
  return _formatRequestDate(event.createdAt);
}

bool _isEventComplete(StockRequestEventType event, StockRequestStatus status) {
  final index = switch (event) {
    StockRequestEventType.submitted => 0,
    StockRequestEventType.underReview => 1,
    StockRequestEventType.stockLocated => 2,
    StockRequestEventType.awaitingCollection => 3,
    StockRequestEventType.inTransit => 4,
    StockRequestEventType.delivered => 5,
    StockRequestEventType.completed => 6,
    StockRequestEventType.issueReported => 6,
    StockRequestEventType.unknown => 0,
  };
  final current = switch (status) {
    StockRequestStatus.newRequest => 1,
    StockRequestStatus.partiallyMatched => 1,
    StockRequestStatus.matched => 2,
    StockRequestStatus.awaitingCollection => 3,
    StockRequestStatus.inTransit || StockRequestStatus.dispatched => 4,
    StockRequestStatus.deliveredPendingConfirmation => 5,
    StockRequestStatus.completed => 6,
    StockRequestStatus.issueReported => 6,
    StockRequestStatus.cancelled => 1,
    StockRequestStatus.unknown => 0,
  };
  return index <= current;
}

String _formatRequestDate(DateTime date) {
  final hour = date.hour.toString().padLeft(2, '0');
  final minute = date.minute.toString().padLeft(2, '0');
  return '${date.day}/${date.month}/${date.year} $hour:$minute';
}

String _shortRequestId(String id) {
  if (id.length <= 8) {
    return 'REQ-$id';
  }
  return 'REQ-${id.substring(id.length - 8)}';
}

class _StockListTile extends StatelessWidget {
  const _StockListTile({
    required this.leading,
    required this.title,
    required this.subtitle,
    required this.trailing,
    this.onTap,
  });

  final Widget leading;
  final String title;
  final Widget subtitle;
  final Widget trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs,
        ),
        leading: leading,
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
        subtitle: DefaultTextStyle.merge(
          style: TextStyle(color: colorScheme.onSurfaceVariant),
          child: subtitle,
        ),
        trailing: trailing,
      ),
    );
  }
}

class _ImageThumb extends ConsumerWidget {
  const _ImageThumb({this.url});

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
        width: 42,
        height: 42,
        child: imageUrl == null
            ? const _ImageThumbPlaceholder()
            : Image.network(
                imageUrl,
                fit: BoxFit.cover,
                headers: headers,
                errorBuilder: (context, error, stackTrace) =>
                    const _ImageThumbPlaceholder(),
              ),
      ),
    );
  }
}

class _ImageThumbPlaceholder extends StatelessWidget {
  const _ImageThumbPlaceholder();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.success.withValues(alpha: 0.12),
      child: const Icon(Icons.local_florist, color: AppColors.success),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _EmptyBand extends StatelessWidget {
  const _EmptyBand({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLowest,
        border: Border.all(color: AppColors.outlineWarm),
        borderRadius: BorderRadius.circular(AppRadii.lg),
      ),
      child: Text(text, style: const TextStyle(color: AppColors.textMuted)),
    );
  }
}

class _InventorySheet extends StatelessWidget {
  const _InventorySheet({this.listing});

  final PlantListing? listing;

  @override
  Widget build(BuildContext context) {
    final current = listing;
    return _StockFormSheet(
      title: current == null ? 'Add listing' : 'Edit listing',
      primaryAction: current == null ? 'Submit for approval' : 'Save changes',
      includePrice: false,
      includeDeliveryNote: false,
      quantityLabel: 'Available quantity',
      photoLabel: 'Add up to 8 photos',
      photoFirst: true,
      stickyAction: true,
      initialPlantName: current?.plantName,
      initialCommonNameAr: current?.commonNameAr,
      initialCategory: current?.category,
      initialSpecification: current?.specification,
      initialQuantity: current?.availableQuantity,
      initialPrice: current?.wholesalePriceAed,
      initialNotes: current?.notes,
      onSubmit: (ref, values) {
        if (current != null) {
          return ref
              .read(stockExchangeViewModelProvider.notifier)
              .updateInventoryListing(
                listingId: current.id,
                plantName: values.plantName,
                commonNameAr: values.commonNameAr,
                category: values.category,
                specification: values.specification,
                availableQuantity: values.quantity,
                wholesalePriceAed: values.price,
                notes: values.notes,
                photoPaths: values.photoPaths,
              );
        }
        return ref
            .read(stockExchangeViewModelProvider.notifier)
            .createInventoryListing(
              plantName: values.plantName,
              commonNameAr: values.commonNameAr,
              category: values.category,
              specification: values.specification,
              availableQuantity: values.quantity,
              wholesalePriceAed: values.price,
              notes: values.notes,
              photoPaths: values.photoPaths,
            );
      },
    );
  }
}

class _RequestStockSheet extends ConsumerStatefulWidget {
  const _RequestStockSheet();

  @override
  ConsumerState<_RequestStockSheet> createState() => _RequestStockSheetState();
}

class _RequestStockSheetState extends ConsumerState<_RequestStockSheet> {
  final _formKey = GlobalKey<FormState>();
  final _plantNameController = TextEditingController(text: 'Date palm');
  final _quantityController = TextEditingController(text: '4');
  final _unitController = TextEditingController(text: 'per plant');
  final _preferredSizeController = TextEditingController();
  final _requiredByController = TextEditingController(text: 'Thu, 4 Jun');
  final List<String> _photoPaths = <String>[];
  PlantCategory _selectedCategory = PlantCategory.palms;

  @override
  void dispose() {
    ref
        .read(stockExchangeViewModelProvider.notifier)
        .clearStockRequestSuggestions();
    _plantNameController.dispose();
    _quantityController.dispose();
    _unitController.dispose();
    _preferredSizeController.dispose();
    _requiredByController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final stockState = ref.watch(stockExchangeViewModelProvider);
    final isBusy = stockState.isBusy;
    return FractionallySizedBox(
      heightFactor: 1,
      child: ColoredBox(
        color: _wireWhite,
        child: Form(
          key: _formKey,
          child: Column(
            children: <Widget>[
              Container(
                height: 64,
                decoration: const BoxDecoration(
                  color: _wireWhite,
                  border: Border(bottom: BorderSide(color: _wireBorder)),
                ),
                child: Row(
                  children: <Widget>[
                    const SizedBox(width: 14),
                    IconButton(
                      tooltip: 'Close',
                      onPressed: () => Navigator.of(context).pop(),
                      iconSize: 22,
                      icon: const Icon(Icons.close, color: _wireText),
                    ),
                    const Expanded(
                      child: Text(
                        'New sourcing request',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: _wireText,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 62),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(30, 22, 30, 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      _RequestSuggestionField(
                        controller: _plantNameController,
                        label: 'PLANT NAME',
                        suggestions: stockState.stockRequestSuggestions,
                        isLoading: stockState.stockRequestSuggestionsLoading,
                        onChanged: _searchSuggestions,
                        onSuggestionSelected: _selectSuggestion,
                      ),
                      _RequestWireCategoryDropdown(
                        value: _selectedCategory,
                        onChanged: (category) {
                          if (category != null) {
                            setState(() => _selectedCategory = category);
                            _searchSuggestions(_plantNameController.text);
                          }
                        },
                      ),
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: _RequestWireField(
                              controller: _quantityController,
                              label: 'QUANTITY',
                              keyboardType: TextInputType.number,
                              inputFormatters: <TextInputFormatter>[
                                FilteringTextInputFormatter.digitsOnly,
                              ],
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _RequestWireField(
                              controller: _unitController,
                              label: 'UNIT',
                            ),
                          ),
                        ],
                      ),
                      _RequestWireField(
                        controller: _preferredSizeController,
                        label: 'PREFERRED SIZE',
                        hintText: 'e.g. 60cm pot',
                        required: false,
                      ),
                      _RequestWireField(
                        controller: _requiredByController,
                        label: 'REQUIRED BY',
                        validator: _validateRequiredBy,
                      ),
                      _ReferencePhotoPicker(
                        paths: _photoPaths,
                        onPick: _pickPhoto,
                      ),
                    ],
                  ),
                ),
              ),
              Container(
                padding: EdgeInsets.fromLTRB(
                  30,
                  10,
                  30,
                  MediaQuery.viewInsetsOf(context).bottom + 10,
                ),
                decoration: const BoxDecoration(
                  color: _wireWhite,
                  border: Border(top: BorderSide(color: _wireBorder)),
                ),
                child: SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: FilledButton(
                    onPressed: isBusy ? null : _submit,
                    style: FilledButton.styleFrom(
                      backgroundColor: _wireAction,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                      textStyle: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    child: Text(isBusy ? 'Submitting...' : 'Submit request'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pickPhoto() async {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 82,
      maxWidth: 1600,
    );
    if (picked != null && mounted) {
      setState(() {
        _photoPaths
          ..clear()
          ..add(picked.path);
      });
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    final quantity = int.tryParse(_quantityController.text.trim());
    if (quantity == null || quantity <= 0) {
      return;
    }
    final requiredBy = _parseWireDate(_requiredByController.text);
    if (requiredBy == null || !_isFutureRequestDate(requiredBy)) {
      return;
    }
    final success = await ref
        .read(stockExchangeViewModelProvider.notifier)
        .createStockRequest(
          plantName: _plantNameController.text.trim(),
          category: _selectedCategory,
          specification: _emptyToNull(_preferredSizeController.text),
          quantity: quantity,
          requiredBy: requiredBy,
          referencePhotoPath: _photoPaths.isEmpty ? null : _photoPaths.first,
        );
    if (success && mounted) {
      ref
          .read(stockExchangeViewModelProvider.notifier)
          .clearStockRequestSuggestions();
      Navigator.of(context).pop();
    }
  }

  void _searchSuggestions(String value) {
    ref
        .read(stockExchangeViewModelProvider.notifier)
        .searchStockRequestSuggestions(
          query: value,
          category: _selectedCategory,
        );
  }

  void _selectSuggestion(PlantRequestSuggestion suggestion) {
    final specification = suggestion.specification;
    setState(() {
      _plantNameController.text = suggestion.plantName;
      _plantNameController.selection = TextSelection.collapsed(
        offset: _plantNameController.text.length,
      );
      _selectedCategory = suggestion.category;
      if (specification != null && specification.trim().isNotEmpty) {
        _preferredSizeController.text = specification;
      }
    });
    ref
        .read(stockExchangeViewModelProvider.notifier)
        .clearStockRequestSuggestions();
    FocusScope.of(context).unfocus();
  }

  DateTime? _parseWireDate(String value) {
    final trimmed = value.trim();
    final parts = trimmed.split(',');
    final datePart = parts.length == 2 ? parts.last.trim() : trimmed;
    final datePieces = datePart.split(RegExp(r'\s+'));
    if (datePieces.length < 2) {
      return null;
    }
    final day = int.tryParse(datePieces.first);
    final monthKey = datePieces[1].toLowerCase();
    if (monthKey.length < 3) {
      return null;
    }
    final month = const <String, int>{
      'jan': 1,
      'feb': 2,
      'mar': 3,
      'apr': 4,
      'may': 5,
      'jun': 6,
      'jul': 7,
      'aug': 8,
      'sep': 9,
      'oct': 10,
      'nov': 11,
      'dec': 12,
    }[monthKey.substring(0, 3)];
    if (day == null || month == null) {
      return null;
    }
    final now = DateTime.now();
    final parsedThisYear = DateTime(now.year, month, day);
    return parsedThisYear.isBefore(DateTime(now.year, now.month, now.day))
        ? DateTime(now.year + 1, month, day)
        : parsedThisYear;
  }

  String? _validateRequiredBy(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Required';
    }
    final parsed = _parseWireDate(value);
    if (parsed == null) {
      return 'Use a valid date';
    }
    if (!_isFutureRequestDate(parsed)) {
      return 'Use tomorrow or later';
    }
    return null;
  }

  String? _emptyToNull(String value) {
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }
}

class _StockFormSheet extends ConsumerStatefulWidget {
  const _StockFormSheet({
    required this.title,
    required this.primaryAction,
    required this.includePrice,
    required this.includeDeliveryNote,
    required this.quantityLabel,
    required this.photoLabel,
    required this.onSubmit,
    this.initialPlantName,
    this.initialCommonNameAr,
    this.initialCategory,
    this.initialSpecification,
    this.initialQuantity,
    this.initialPrice,
    this.initialNotes,
    this.photoFirst = false,
    this.stickyAction = false,
  });

  final String title;
  final String primaryAction;
  final bool includePrice;
  final bool includeDeliveryNote;
  final String quantityLabel;
  final String photoLabel;
  final Future<bool> Function(WidgetRef ref, _StockFormValues values) onSubmit;
  final bool photoFirst;
  final bool stickyAction;
  final String? initialPlantName;
  final String? initialCommonNameAr;
  final PlantCategory? initialCategory;
  final String? initialSpecification;
  final int? initialQuantity;
  final double? initialPrice;
  final String? initialNotes;

  @override
  ConsumerState<_StockFormSheet> createState() => _StockFormSheetState();
}

class _StockFormSheetState extends ConsumerState<_StockFormSheet> {
  final _formKey = GlobalKey<FormState>();
  final _plantNameController = TextEditingController();
  final _commonNameArController = TextEditingController();
  PlantCategory _selectedCategory = PlantCategory.palms;
  final _specificationController = TextEditingController();
  final _quantityController = TextEditingController();
  final _priceController = TextEditingController();
  final _deliveryController = TextEditingController();
  final _notesController = TextEditingController();
  final List<String> _photoPaths = <String>[];

  @override
  void initState() {
    super.initState();
    _plantNameController.text = widget.initialPlantName ?? '';
    _commonNameArController.text = widget.initialCommonNameAr ?? '';
    _selectedCategory = widget.initialCategory ?? PlantCategory.palms;
    _specificationController.text = widget.initialSpecification ?? '';
    _quantityController.text = widget.initialQuantity?.toString() ?? '';
    _priceController.text = widget.initialPrice?.toString() ?? '';
    _notesController.text = widget.initialNotes ?? '';
  }

  @override
  void dispose() {
    _plantNameController.dispose();
    _commonNameArController.dispose();
    _specificationController.dispose();
    _quantityController.dispose();
    _priceController.dispose();
    _deliveryController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isBusy = ref.watch(stockExchangeViewModelProvider).isBusy;
    final formFields = widget.stickyAction
        ? <Widget>[
            _WirePhotoPicker(
              label: widget.photoLabel,
              paths: _photoPaths,
              onPick: _pickPhoto,
            ),
            const SizedBox(height: 18),
            _WireField(
              controller: _plantNameController,
              label: 'Common name (EN)',
            ),
            _WireField(
              controller: _commonNameArController,
              label: 'Common name (AR)',
              required: false,
            ),
            _WireCategoryDropdown(
              value: _selectedCategory,
              onChanged: (category) {
                if (category != null) {
                  setState(() => _selectedCategory = category);
                }
              },
            ),
            _WireField(
              controller: _specificationController,
              label: 'Pot / plant size',
              required: false,
            ),
            _WireField(
              controller: _quantityController,
              label: widget.quantityLabel,
              keyboardType: TextInputType.number,
            ),
          ]
        : <Widget>[
            if (widget.photoFirst) ...<Widget>[
              _PhotoPicker(
                label: widget.photoLabel,
                paths: _photoPaths,
                onPick: _pickPhoto,
              ),
              const SizedBox(height: AppSpacing.lg),
            ],
            _Field(controller: _plantNameController, label: 'Common name (EN)'),
            if (widget.photoFirst)
              _Field(
                controller: _commonNameArController,
                label: 'Common name (AR)',
                required: false,
              ),
            DropdownButtonFormField<PlantCategory>(
              initialValue: _selectedCategory,
              decoration: const InputDecoration(labelText: 'Category'),
              items: PlantCategory.selectable
                  .map(
                    (category) => DropdownMenuItem<PlantCategory>(
                      value: category,
                      child: Text(category.label),
                    ),
                  )
                  .toList(),
              onChanged: (category) {
                if (category != null) {
                  setState(() => _selectedCategory = category);
                }
              },
            ),
            const SizedBox(height: AppSpacing.md),
            _Field(
              controller: _specificationController,
              label: widget.photoFirst
                  ? 'Pot / plant size'
                  : 'Plant size / specification',
              required: false,
            ),
            _Field(
              controller: _quantityController,
              label: widget.quantityLabel,
              keyboardType: TextInputType.number,
            ),
            if (widget.includePrice)
              _Field(
                controller: _priceController,
                label: 'Wholesale price (AED)',
                required: false,
                keyboardType: TextInputType.number,
                helperText: 'Used only by GreenWarriors for pricing analysis.',
              ),
            if (widget.includeDeliveryNote)
              _Field(
                controller: _deliveryController,
                label: 'Delivery note',
                required: false,
              ),
            _Field(
              controller: _notesController,
              label: 'Notes',
              required: false,
            ),
            if (!widget.photoFirst) ...<Widget>[
              const SizedBox(height: AppSpacing.sm),
              _PhotoPicker(
                label: widget.photoLabel,
                paths: _photoPaths,
                onPick: _pickPhoto,
              ),
            ],
          ];

    final action = SizedBox(
      width: double.infinity,
      height: widget.stickyAction ? 52 : null,
      child: FilledButton(
        style: widget.stickyAction
            ? FilledButton.styleFrom(
                backgroundColor: _wireAction,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                textStyle: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              )
            : null,
        onPressed: isBusy ? null : _submit,
        child: Text(isBusy ? 'Saving...' : widget.primaryAction),
      ),
    );

    if (widget.stickyAction) {
      return SafeArea(
        child: ColoredBox(
          color: _wireWhite,
          child: Form(
            key: _formKey,
            child: Column(
              children: <Widget>[
                Container(
                  height: 64,
                  decoration: const BoxDecoration(
                    color: _wireWhite,
                    border: Border(bottom: BorderSide(color: _wireBorder)),
                  ),
                  child: Row(
                    children: <Widget>[
                      const SizedBox(width: 14),
                      IconButton(
                        tooltip: 'Close',
                        onPressed: () => Navigator.of(context).pop(),
                        iconSize: 20,
                        icon: const Icon(Icons.close, color: _wireText),
                      ),
                      const Expanded(
                        child: Text(
                          'Add listing',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: _wireText,
                          ),
                        ),
                      ),
                      const SizedBox(width: 62),
                    ],
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(30, 22, 30, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: formFields,
                    ),
                  ),
                ),
                Container(
                  padding: EdgeInsets.fromLTRB(
                    30,
                    10,
                    30,
                    MediaQuery.viewInsetsOf(context).bottom + 10,
                  ),
                  decoration: const BoxDecoration(
                    color: _wireWhite,
                    border: Border(top: BorderSide(color: _wireBorder)),
                  ),
                  child: action,
                ),
              ],
            ),
          ),
        ),
      );
    }

    return SafeArea(
      child: AppContentFrame(
        maxWidth: 560,
        padding: EdgeInsets.fromLTRB(
          AppSpacing.lg,
          0,
          AppSpacing.lg,
          MediaQuery.viewInsetsOf(context).bottom + AppSpacing.lg,
        ),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Row(
                children: <Widget>[
                  IconButton(
                    tooltip: 'Close',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                  ),
                  Expanded(
                    child: Text(
                      widget.title,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 48),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: formFields,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              action,
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pickPhoto() async {
    final picked = await ImagePicker().pickMultiImage(
      imageQuality: 82,
      maxWidth: 1600,
      limit: 8,
    );
    if (picked.isNotEmpty && mounted) {
      setState(() {
        _photoPaths
          ..clear()
          ..addAll(picked.take(8).map((image) => image.path));
      });
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    final success = await widget.onSubmit(
      ref,
      _StockFormValues(
        plantName: _plantNameController.text.trim(),
        commonNameAr: _emptyToNull(_commonNameArController.text),
        category: _selectedCategory,
        specification: _emptyToNull(_specificationController.text),
        quantity: int.parse(_quantityController.text.trim()),
        price: double.tryParse(_priceController.text.trim()),
        deliveryNote: _emptyToNull(_deliveryController.text),
        notes: _emptyToNull(_notesController.text),
        photoPaths: List<String>.unmodifiable(_photoPaths),
      ),
    );
    if (success && mounted) {
      Navigator.of(context).pop();
    }
  }

  String? _emptyToNull(String value) {
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }
}

class _Field extends StatelessWidget {
  const _Field({
    required this.controller,
    required this.label,
    this.required = true,
    this.keyboardType,
    this.helperText,
    this.minLines = 1,
    this.readOnly = false,
    this.onTap,
  });

  final TextEditingController controller;
  final String label;
  final bool required;
  final TextInputType? keyboardType;
  final String? helperText;
  final int minLines;
  final bool readOnly;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: TextFormField(
        controller: controller,
        readOnly: readOnly,
        onTap: onTap,
        keyboardType: keyboardType,
        minLines: minLines,
        maxLines: minLines > 1 ? minLines + 1 : 1,
        decoration: InputDecoration(labelText: label, helperText: helperText),
        validator: required
            ? (value) =>
                  value == null || value.trim().isEmpty ? 'Required' : null
            : null,
      ),
    );
  }
}

class _RequestWireField extends StatelessWidget {
  const _RequestWireField({
    required this.controller,
    required this.label,
    this.required = true,
    this.keyboardType,
    this.hintText,
    this.inputFormatters,
    this.validator,
  });

  final TextEditingController controller;
  final String label;
  final bool required;
  final TextInputType? keyboardType;
  final String? hintText;
  final List<TextInputFormatter>? inputFormatters;
  final FormFieldValidator<String>? validator;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 17),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            label,
            style: const TextStyle(
              color: _wireMuted,
              fontSize: 12.5,
              height: 1.15,
              letterSpacing: 1.1,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: controller,
            keyboardType: keyboardType,
            inputFormatters: inputFormatters,
            style: const TextStyle(
              color: _wireText,
              fontSize: 16,
              height: 1.15,
              fontWeight: FontWeight.w500,
            ),
            decoration: InputDecoration(
              hintText: hintText,
              hintStyle: const TextStyle(
                color: Color(0xFF9A948B),
                fontWeight: FontWeight.w500,
              ),
              filled: true,
              fillColor: _wireWhite,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 15,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),
                borderSide: const BorderSide(color: _wireBorder, width: 1.35),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),
                borderSide: const BorderSide(color: _wireTeal, width: 1.6),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),
                borderSide: const BorderSide(color: AppColors.danger),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),
                borderSide: const BorderSide(color: AppColors.danger),
              ),
            ),
            validator:
                validator ??
                (required
                    ? (value) => value == null || value.trim().isEmpty
                          ? 'Required'
                          : null
                    : null),
          ),
        ],
      ),
    );
  }
}

class _RequestSuggestionField extends StatelessWidget {
  const _RequestSuggestionField({
    required this.controller,
    required this.label,
    required this.suggestions,
    required this.isLoading,
    required this.onChanged,
    required this.onSuggestionSelected,
  });

  final TextEditingController controller;
  final String label;
  final List<PlantRequestSuggestion> suggestions;
  final bool isLoading;
  final ValueChanged<String> onChanged;
  final ValueChanged<PlantRequestSuggestion> onSuggestionSelected;

  @override
  Widget build(BuildContext context) {
    final showDropdown = isLoading || suggestions.isNotEmpty;
    return Padding(
      padding: const EdgeInsets.only(bottom: 17),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            label,
            style: const TextStyle(
              color: _wireMuted,
              fontSize: 12.5,
              height: 1.15,
              letterSpacing: 1.1,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: controller,
            onChanged: onChanged,
            textInputAction: TextInputAction.next,
            style: const TextStyle(
              color: _wireText,
              fontSize: 16,
              height: 1.15,
              fontWeight: FontWeight.w500,
            ),
            decoration: InputDecoration(
              filled: true,
              fillColor: _wireWhite,
              suffixIcon: isLoading
                  ? const Padding(
                      padding: EdgeInsets.all(13),
                      child: SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    )
                  : const Icon(Icons.keyboard_arrow_down, color: _wireMuted),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 15,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),
                borderSide: const BorderSide(color: _wireBorder, width: 1.35),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),
                borderSide: const BorderSide(color: _wireTeal, width: 1.6),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),
                borderSide: const BorderSide(color: AppColors.danger),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),
                borderSide: const BorderSide(color: AppColors.danger),
              ),
            ),
            validator: (value) =>
                value == null || value.trim().isEmpty ? 'Required' : null,
          ),
          if (showDropdown) ...<Widget>[
            const SizedBox(height: 8),
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 242),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: _wireWhite,
                  border: Border.all(color: _wireBorder, width: 1.25),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: suggestions.isEmpty
                      ? const _RequestSuggestionLoadingRow()
                      : ListView.separated(
                          shrinkWrap: true,
                          padding: EdgeInsets.zero,
                          itemCount: suggestions.length,
                          separatorBuilder: (_, _) =>
                              const Divider(height: 1, color: _wireBorder),
                          itemBuilder: (context, index) {
                            final suggestion = suggestions[index];
                            return _RequestSuggestionTile(
                              suggestion: suggestion,
                              onTap: () => onSuggestionSelected(suggestion),
                            );
                          },
                        ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _RequestSuggestionLoadingRow extends StatelessWidget {
  const _RequestSuggestionLoadingRow();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      height: 54,
      child: Center(
        child: SizedBox.square(
          dimension: 18,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      ),
    );
  }
}

class _RequestSuggestionTile extends StatelessWidget {
  const _RequestSuggestionTile({required this.suggestion, required this.onTap});

  final PlantRequestSuggestion suggestion;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final specification = suggestion.specification;
    final subtitleParts = <String>[
      if (specification != null && specification.trim().isNotEmpty)
        specification,
      suggestion.source.label,
      if (suggestion.availableQuantity > 0)
        '${suggestion.availableQuantity} available',
    ];
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
        child: Row(
          children: <Widget>[
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: _wireNote,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: _wireBorder),
              ),
              child: const Icon(
                Icons.local_florist_outlined,
                size: 18,
                color: _wireTeal,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    suggestion.plantName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: _wireText,
                      fontSize: 15.5,
                      height: 1.15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitleParts.join(' · '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: _wireMuted,
                      fontSize: 12.5,
                      height: 1.15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Text(
              suggestion.category.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: _wireMuted,
                fontSize: 12,
                height: 1.15,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RequestWireCategoryDropdown extends StatelessWidget {
  const _RequestWireCategoryDropdown({
    required this.value,
    required this.onChanged,
  });

  final PlantCategory value;
  final ValueChanged<PlantCategory?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 17),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Text(
            'CATEGORY',
            style: TextStyle(
              color: _wireMuted,
              fontSize: 12.5,
              height: 1.15,
              letterSpacing: 1.1,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<PlantCategory>(
            key: ValueKey<PlantCategory>(value),
            initialValue: value,
            dropdownColor: _wireWhite,
            iconEnabledColor: _wireMuted,
            style: const TextStyle(
              color: _wireText,
              fontSize: 16,
              height: 1.15,
              fontWeight: FontWeight.w500,
            ),
            decoration: InputDecoration(
              filled: true,
              fillColor: _wireWhite,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 15,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),
                borderSide: const BorderSide(color: _wireBorder, width: 1.35),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),
                borderSide: const BorderSide(color: _wireTeal, width: 1.6),
              ),
            ),
            items: PlantCategory.selectable
                .map(
                  (category) => DropdownMenuItem<PlantCategory>(
                    value: category,
                    child: Text(category.label),
                  ),
                )
                .toList(),
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

class _WireField extends StatelessWidget {
  const _WireField({
    required this.controller,
    required this.label,
    this.required = true,
    this.keyboardType,
  });

  final TextEditingController controller;
  final String label;
  final bool required;
  final TextInputType? keyboardType;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            label,
            style: const TextStyle(
              color: _wireMuted,
              fontSize: 13,
              height: 1.15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 7),
          TextFormField(
            controller: controller,
            keyboardType: keyboardType,
            style: const TextStyle(
              color: _wireText,
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
            decoration: InputDecoration(
              filled: true,
              fillColor: _wireWhite,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 15,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),
                borderSide: const BorderSide(color: _wireBorder, width: 1.35),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),
                borderSide: const BorderSide(color: _wireTeal, width: 1.6),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),
                borderSide: const BorderSide(color: AppColors.danger),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),
                borderSide: const BorderSide(color: AppColors.danger),
              ),
            ),
            validator: required
                ? (value) =>
                      value == null || value.trim().isEmpty ? 'Required' : null
                : null,
          ),
        ],
      ),
    );
  }
}

class _WireCategoryDropdown extends StatelessWidget {
  const _WireCategoryDropdown({required this.value, required this.onChanged});

  final PlantCategory value;
  final ValueChanged<PlantCategory?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Text(
            'Category',
            style: TextStyle(
              color: _wireMuted,
              fontSize: 13,
              height: 1.15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 7),
          DropdownButtonFormField<PlantCategory>(
            initialValue: value,
            dropdownColor: _wireWhite,
            iconEnabledColor: _wireMuted,
            style: const TextStyle(
              color: _wireText,
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
            decoration: InputDecoration(
              filled: true,
              fillColor: _wireWhite,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 15,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),
                borderSide: const BorderSide(color: _wireBorder, width: 1.35),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),
                borderSide: const BorderSide(color: _wireTeal, width: 1.6),
              ),
            ),
            items: PlantCategory.selectable
                .map(
                  (category) => DropdownMenuItem<PlantCategory>(
                    value: category,
                    child: Text(category.label),
                  ),
                )
                .toList(),
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

class _ReferencePhotoPicker extends StatelessWidget {
  const _ReferencePhotoPicker({required this.paths, required this.onPick});

  final List<String> paths;
  final VoidCallback onPick;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Text(
            'REFERENCE PHOTO',
            style: TextStyle(
              color: _wireMuted,
              fontSize: 12.5,
              height: 1.15,
              letterSpacing: 1.1,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: <Widget>[
              GestureDetector(
                onTap: onPick,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    width: 78,
                    height: 78,
                    color: const Color(0xFFE4DED3),
                    child: paths.isEmpty
                        ? null
                        : Image.file(File(paths.first), fit: BoxFit.cover),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              GestureDetector(
                onTap: onPick,
                child: CustomPaint(
                  painter: _DashedBorderPainter(
                    color: _wireBorder,
                    radius: 12,
                    strokeWidth: 1.6,
                  ),
                  child: Container(
                    width: 78,
                    height: 78,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: _wireWhite,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.photo_camera_outlined,
                      size: 21,
                      color: Color(0xFF948E85),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _WirePhotoPicker extends StatelessWidget {
  const _WirePhotoPicker({
    required this.label,
    required this.paths,
    required this.onPick,
  });

  final String label;
  final List<String> paths;
  final VoidCallback onPick;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPick,
      child: CustomPaint(
        painter: _DashedBorderPainter(
          color: _wireBorder,
          radius: 16,
          strokeWidth: 1.6,
        ),
        child: Container(
          height: 158,
          width: double.infinity,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: _wireWhite,
            borderRadius: BorderRadius.circular(16),
          ),
          child: paths.isEmpty
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    const Icon(
                      Icons.photo_camera_outlined,
                      size: 22,
                      color: _wireMuted,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      label,
                      style: const TextStyle(
                        color: _wireMuted,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(14),
                  scrollDirection: Axis.horizontal,
                  itemBuilder: (context, index) => ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.file(
                      File(paths[index]),
                      width: 96,
                      height: 124,
                      fit: BoxFit.cover,
                    ),
                  ),
                  separatorBuilder: (_, _) => const SizedBox(width: 10),
                  itemCount: paths.length,
                ),
        ),
      ),
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  const _DashedBorderPainter({
    required this.color,
    required this.radius,
    required this.strokeWidth,
  });

  final Color color;
  final double radius;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    );
    final path = Path()..addRRect(rrect);
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      const dash = 6.0;
      const gap = 5.0;
      while (distance < metric.length) {
        final next = distance + dash;
        canvas.drawPath(metric.extractPath(distance, next), paint);
        distance = next + gap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedBorderPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.radius != radius ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}

class _PhotoPicker extends StatelessWidget {
  const _PhotoPicker({
    required this.label,
    required this.paths,
    required this.onPick,
  });

  final String label;
  final List<String> paths;
  final VoidCallback onPick;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        DecoratedBox(
          decoration: BoxDecoration(
            color: colorScheme.surfaceContainerLowest,
            border: Border.all(color: colorScheme.outlineVariant),
            borderRadius: BorderRadius.circular(AppRadii.lg),
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                OutlinedButton.icon(
                  onPressed: onPick,
                  icon: const Icon(Icons.add_a_photo),
                  label: Text(
                    paths.isEmpty
                        ? '$label (up to 8)'
                        : '${paths.length} selected',
                  ),
                ),
                if (paths.isNotEmpty) ...<Widget>[
                  const SizedBox(height: AppSpacing.sm),
                  SizedBox(
                    height: 56,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemBuilder: (context, index) {
                        return ClipRRect(
                          borderRadius: BorderRadius.circular(AppRadii.md),
                          child: Image.file(
                            File(paths[index]),
                            width: 56,
                            height: 56,
                            fit: BoxFit.cover,
                          ),
                        );
                      },
                      separatorBuilder: (_, _) =>
                          const SizedBox(width: AppSpacing.xs),
                      itemCount: paths.length,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _StockFormValues {
  const _StockFormValues({
    required this.plantName,
    required this.category,
    required this.quantity,
    this.commonNameAr,
    this.specification,
    this.price,
    this.deliveryNote,
    this.notes,
    this.photoPaths = const <String>[],
  });

  final String plantName;
  final String? commonNameAr;
  final PlantCategory category;
  final String? specification;
  final int quantity;
  final double? price;
  final String? deliveryNote;
  final String? notes;
  final List<String> photoPaths;
}
