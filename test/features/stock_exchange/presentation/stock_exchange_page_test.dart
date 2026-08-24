import 'package:flutter/material.dart';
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
import 'package:green_warrior_app/features/stock_exchange/presentation/pages/stock_exchange_page.dart';
import 'package:green_warrior_app/features/stock_exchange/presentation/view_models/stock_exchange_dependencies.dart';
import 'package:green_warrior_app/features/stock_exchange/presentation/view_models/stock_exchange_view_model.dart';

void main() {
  testWidgets(
    'request success can track the submitted request and home has no search bar',
    (tester) async {
      final repository = _FakeRepository();
      final container = ProviderContainer(
        overrides: [
          stockExchangeRepositoryProvider.overrideWithValue(repository),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(home: StockExchangePage()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Welcome back'), findsOneWidget);
      expect(find.text('Search plant or category'), findsNothing);

      await container
          .read(stockExchangeViewModelProvider.notifier)
          .createStockRequest(
            plantName: 'Date palm',
            category: PlantCategory.palms,
            quantity: 4,
            specification: '60cm pot',
            requiredBy: DateTime.now().add(const Duration(days: 1)),
          );
      await tester.pumpAndSettle();

      expect(find.text('Request submitted'), findsOneWidget);
      expect(find.text('Track this request'), findsOneWidget);

      await tester.tap(find.text('Track this request'));
      await tester.pumpAndSettle();

      expect(find.text('Request status'), findsOneWidget);
      expect(find.text('Date palm × 4'), findsOneWidget);
      expect(repository.requestDetailCalls, 1);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('loads fresh data whenever a nursery destination opens', (
    tester,
  ) async {
    final repository = _FakeRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          stockExchangeRepositoryProvider.overrideWithValue(repository),
        ],
        child: const MaterialApp(home: StockExchangePage()),
      ),
    );
    await tester.pumpAndSettle();

    expect(repository.dashboardCalls, 1);

    await tester.tap(find.text('Browse'));
    await tester.pumpAndSettle();
    expect(repository.inventoryCalls, 1);

    await tester.tap(find.text('Requests'));
    await tester.pumpAndSettle();
    expect(repository.requestCalls, 1);

    await tester.tap(find.text('Inbox'));
    await tester.pumpAndSettle();
    expect(repository.dashboardCalls, 2);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(repository.dashboardCalls, 3);

    await tester.tap(find.text('Manage inventory'));
    await tester.pumpAndSettle();
    expect(repository.myInventoryCalls, 1);

    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    expect(repository.dashboardCalls, 4);

    await tester.tap(find.text('Browse'));
    await tester.pumpAndSettle();
    expect(repository.inventoryCalls, 2);
    expect(tester.takeException(), isNull);
  });

  testWidgets('back returns to home before showing the app exit dialog', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          stockExchangeRepositoryProvider.overrideWithValue(_FakeRepository()),
        ],
        child: const MaterialApp(home: StockExchangePage()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Requests'));
    await tester.pumpAndSettle();
    expect(
      find.text('Follow the sourcing requests raised by your nursery.'),
      findsOneWidget,
    );

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('Close app?'), findsNothing);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Close app?'), findsOneWidget);

    await tester.tap(find.widgetWithText(TextButton, 'Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Close app?'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}

final class _FakeRepository implements StockExchangeRepository {
  int dashboardCalls = 0;
  int inventoryCalls = 0;
  int myInventoryCalls = 0;
  int requestCalls = 0;
  int requestDetailCalls = 0;

  @override
  Future<AppResult<NurseryDashboard>> loadDashboard() async {
    dashboardCalls += 1;
    return const AppSuccess<NurseryDashboard>(
      NurseryDashboard(
        nurseryName: 'Al Manara Nursery',
        openRequestCount: 3,
        inTransitRequestCount: 1,
        recentActivity: <NurseryDashboardActivity>[],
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
    return AppSuccess<StockRequest>(
      StockRequest(
        id: 'request-2',
        plantName: plantName,
        category: category,
        specification: specification,
        quantity: quantity,
        requiredBy: requiredBy,
        status: StockRequestStatus.newRequest,
        matchedQuantity: 0,
      ),
    );
  }

  @override
  Future<AppResult<StockRequest>> loadRequestDetail(String requestId) async {
    requestDetailCalls++;
    return const AppSuccess<StockRequest>(
      StockRequest(
        id: 'request-2',
        plantName: 'Date palm',
        category: PlantCategory.palms,
        specification: '60cm pot',
        quantity: 4,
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
  Future<AppResult<List<StockRequest>>> loadRequests() async {
    requestCalls += 1;
    return const AppSuccess<List<StockRequest>>(<StockRequest>[]);
  }

  @override
  Future<AppResult<List<PlantRequestSuggestion>>> loadStockRequestSuggestions({
    required String query,
    PlantCategory? category,
    int limit = 10,
  }) async {
    return const AppSuccess<List<PlantRequestSuggestion>>(
      <PlantRequestSuggestion>[
        PlantRequestSuggestion(
          plantName: 'Date palm',
          category: PlantCategory.palms,
          specification: '60cm pot',
          availableQuantity: 120,
          inventoryCount: 4,
          myPreviousRequestCount: 2,
          globalRequestCount: 18,
          source: PlantRequestSuggestionSource.inventoryAndHistory,
        ),
      ],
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
    inventoryCalls += 1;
    return const AppSuccess<PaginatedPage<PlantListing>>(
      PaginatedPage<PlantListing>(
        items: <PlantListing>[],
        page: 0,
        size: 20,
        totalItems: 0,
        totalPages: 0,
        hasNext: false,
      ),
    );
  }

  @override
  Future<AppResult<PaginatedPage<PlantListing>>> loadMyInventory({
    required int page,
    required int size,
  }) async {
    myInventoryCalls += 1;
    return const AppSuccess<PaginatedPage<PlantListing>>(
      PaginatedPage<PlantListing>(
        items: <PlantListing>[],
        page: 0,
        size: 50,
        totalItems: 0,
        totalPages: 0,
        hasNext: false,
      ),
    );
  }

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
        id: 'listing-new',
        plantName: plantName,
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
        category: category,
        availableQuantity: availableQuantity,
      ),
    );
  }
}
