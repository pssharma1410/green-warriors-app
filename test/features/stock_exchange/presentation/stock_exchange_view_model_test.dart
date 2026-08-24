import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:green_warrior_app/core/result/app_result.dart';
import 'package:green_warrior_app/features/stock_exchange/domain/entities/nursery_dashboard.dart';
import 'package:green_warrior_app/features/stock_exchange/domain/entities/paginated_page.dart';
import 'package:green_warrior_app/features/stock_exchange/domain/entities/plant_category.dart';
import 'package:green_warrior_app/features/stock_exchange/domain/entities/plant_listing.dart';
import 'package:green_warrior_app/features/stock_exchange/domain/entities/plant_request_suggestion.dart';
import 'package:green_warrior_app/features/stock_exchange/domain/entities/stock_request.dart';
import 'package:green_warrior_app/features/stock_exchange/domain/repositories/stock_exchange_repository.dart';
import 'package:green_warrior_app/features/stock_exchange/presentation/state/stock_exchange_state.dart';
import 'package:green_warrior_app/features/stock_exchange/presentation/view_models/stock_exchange_dependencies.dart';
import 'package:green_warrior_app/features/stock_exchange/presentation/view_models/stock_exchange_view_model.dart';

void main() {
  test('StockExchangeViewModel loads the dashboard with one request', () async {
    final repository = _FakeRepository();
    final container = ProviderContainer(
      overrides: [
        stockExchangeRepositoryProvider.overrideWithValue(repository),
      ],
    );
    addTearDown(container.dispose);

    await container.read(stockExchangeViewModelProvider.notifier).load();

    final state = container.read(stockExchangeViewModelProvider);
    expect(state.status, StockExchangeStatus.ready);
    expect(state.dashboard?.nurseryName, 'Al Manara Nursery');
    expect(state.inventory, isEmpty);
    expect(state.requests, isEmpty);
    expect(repository.dashboardCalls, 1);
    expect(repository.inventoryCalls, 0);
    expect(repository.requestCalls, 0);
  });

  test('createStockRequest rejects today as required-by date', () async {
    final repository = _FakeRepository();
    final container = ProviderContainer(
      overrides: [
        stockExchangeRepositoryProvider.overrideWithValue(repository),
      ],
    );
    addTearDown(container.dispose);

    final now = DateTime.now();
    final success = await container
        .read(stockExchangeViewModelProvider.notifier)
        .createStockRequest(
          plantName: 'Date palm',
          category: PlantCategory.palms,
          quantity: 4,
          requiredBy: DateTime(now.year, now.month, now.day),
        );

    final state = container.read(stockExchangeViewModelProvider);
    expect(success, isFalse);
    expect(repository.createRequestCalls, 0);
    expect(state.errorMessage, 'Required by date must be tomorrow or later.');
  });

  test('createStockRequest rejects past required-by date', () async {
    final repository = _FakeRepository();
    final container = ProviderContainer(
      overrides: [
        stockExchangeRepositoryProvider.overrideWithValue(repository),
      ],
    );
    addTearDown(container.dispose);

    final success = await container
        .read(stockExchangeViewModelProvider.notifier)
        .createStockRequest(
          plantName: 'Date palm',
          category: PlantCategory.palms,
          quantity: 4,
          requiredBy: DateTime.now().subtract(const Duration(days: 1)),
        );

    expect(success, isFalse);
    expect(repository.createRequestCalls, 0);
  });

  test('createStockRequest allows tomorrow as required-by date', () async {
    final repository = _FakeRepository();
    final container = ProviderContainer(
      overrides: [
        stockExchangeRepositoryProvider.overrideWithValue(repository),
      ],
    );
    addTearDown(container.dispose);

    final success = await container
        .read(stockExchangeViewModelProvider.notifier)
        .createStockRequest(
          plantName: 'Date palm',
          category: PlantCategory.palms,
          quantity: 4,
          requiredBy: DateTime.now().add(const Duration(days: 1)),
        );

    expect(success, isTrue);
    expect(repository.createRequestCalls, 1);
  });

  test('stock request suggestions are debounced while typing', () async {
    final repository = _FakeRepository();
    final container = ProviderContainer(
      overrides: [
        stockExchangeRepositoryProvider.overrideWithValue(repository),
      ],
    );
    addTearDown(container.dispose);

    final notifier = container.read(stockExchangeViewModelProvider.notifier);
    notifier.searchStockRequestSuggestions(
      query: 'd',
      category: PlantCategory.palms,
    );
    notifier.searchStockRequestSuggestions(
      query: 'da',
      category: PlantCategory.palms,
    );
    notifier.searchStockRequestSuggestions(
      query: 'dat',
      category: PlantCategory.palms,
    );

    await Future<void>.delayed(const Duration(milliseconds: 380));

    final state = container.read(stockExchangeViewModelProvider);
    expect(repository.suggestionCalls, 1);
    expect(repository.lastSuggestionQuery, 'dat');
    expect(state.stockRequestSuggestions.single.plantName, 'Date palm');
    expect(state.stockRequestSuggestionsLoading, isFalse);
  });
}

final class _FakeRepository implements StockExchangeRepository {
  int dashboardCalls = 0;
  int inventoryCalls = 0;
  int requestCalls = 0;
  int createRequestCalls = 0;
  int suggestionCalls = 0;
  String? lastSuggestionQuery;

  @override
  Future<AppResult<PlantListing>> createInventoryListing({
    required String plantName,
    required PlantCategory category,
    required int availableQuantity,
    String? commonNameAr,
    String? specification,
    double? wholesalePriceAed,
    String? notes,
    List<String> photoPaths = const <String>[],
  }) async {
    return AppSuccess<PlantListing>(
      PlantListing(
        id: 'listing-2',
        plantName: plantName,
        commonNameAr: commonNameAr,
        category: category,
        availableQuantity: availableQuantity,
      ),
    );
  }

  @override
  Future<AppResult<PlantListing>> updateInventoryListing({
    required String listingId,
    required String plantName,
    required PlantCategory category,
    required int availableQuantity,
    String? commonNameAr,
    String? specification,
    double? wholesalePriceAed,
    String? notes,
    List<String> photoPaths = const <String>[],
  }) async {
    return AppSuccess<PlantListing>(
      PlantListing(
        id: listingId,
        plantName: plantName,
        commonNameAr: commonNameAr,
        category: category,
        availableQuantity: availableQuantity,
      ),
    );
  }

  @override
  Future<AppResult<StockRequest>> createStockRequest({
    required String plantName,
    required PlantCategory category,
    required int quantity,
    String? specification,
    DateTime? requiredBy,
    String? deliveryNote,
    String? notes,
    String? referencePhotoPath,
  }) async {
    createRequestCalls++;
    return AppSuccess<StockRequest>(
      StockRequest(
        id: 'request-2',
        plantName: plantName,
        category: category,
        quantity: quantity,
        status: StockRequestStatus.newRequest,
        matchedQuantity: 0,
      ),
    );
  }

  @override
  Future<AppResult<PaginatedPage<PlantListing>>> loadInventory({
    required int page,
    required int size,
    String? search,
    Set<PlantCategory> categories = const <PlantCategory>{},
    bool availableOnly = true,
  }) async {
    inventoryCalls++;
    return const AppSuccess<PaginatedPage<PlantListing>>(
      PaginatedPage<PlantListing>(
        items: <PlantListing>[
          PlantListing(
            id: 'listing-1',
            plantName: 'Date palm',
            category: PlantCategory.palms,
            availableQuantity: 28,
          ),
        ],
        page: 0,
        size: 20,
        totalItems: 1,
        totalPages: 1,
        hasNext: false,
      ),
    );
  }

  @override
  Future<AppResult<PaginatedPage<PlantListing>>> loadMyInventory({
    required int page,
    required int size,
  }) async {
    return const AppSuccess<PaginatedPage<PlantListing>>(
      PaginatedPage<PlantListing>(
        items: <PlantListing>[
          PlantListing(
            id: 'listing-1',
            plantName: 'Date palm',
            category: PlantCategory.palms,
            availableQuantity: 28,
          ),
        ],
        page: 0,
        size: 50,
        totalItems: 1,
        totalPages: 1,
        hasNext: false,
      ),
    );
  }

  @override
  Future<AppResult<List<StockRequest>>> loadRequests() async {
    requestCalls++;
    return const AppSuccess<List<StockRequest>>(<StockRequest>[
      StockRequest(
        id: 'request-1',
        plantName: 'Rose',
        category: PlantCategory.shrubs,
        quantity: 10,
        status: StockRequestStatus.newRequest,
        matchedQuantity: 0,
      ),
    ]);
  }

  @override
  Future<AppResult<List<PlantRequestSuggestion>>> loadStockRequestSuggestions({
    required String query,
    PlantCategory? category,
    int limit = 10,
  }) async {
    suggestionCalls++;
    lastSuggestionQuery = query;
    return const AppSuccess<List<PlantRequestSuggestion>>(
      <PlantRequestSuggestion>[
        PlantRequestSuggestion(
          plantName: 'Date palm',
          category: PlantCategory.palms,
          availableQuantity: 20,
          inventoryCount: 2,
          myPreviousRequestCount: 1,
          globalRequestCount: 8,
          source: PlantRequestSuggestionSource.inventoryAndHistory,
        ),
      ],
    );
  }

  @override
  Future<AppResult<StockRequest>> loadRequestDetail(String requestId) async {
    return AppSuccess<StockRequest>(
      StockRequest(
        id: requestId,
        plantName: 'Rose',
        category: PlantCategory.shrubs,
        quantity: 10,
        status: StockRequestStatus.newRequest,
        matchedQuantity: 0,
      ),
    );
  }

  @override
  Future<AppResult<StockRequest>> confirmReceived(String requestId) async {
    return loadRequestDetail(requestId);
  }

  @override
  Future<AppResult<StockRequest>> reportIssue({
    required String requestId,
    String? notes,
  }) async {
    return loadRequestDetail(requestId);
  }

  @override
  Future<AppResult<NurseryDashboard>> loadDashboard() async {
    dashboardCalls++;
    return const AppSuccess<NurseryDashboard>(
      NurseryDashboard(
        nurseryName: 'Al Manara Nursery',
        openRequestCount: 3,
        inTransitRequestCount: 1,
        recentActivity: <NurseryDashboardActivity>[],
      ),
    );
  }
}
