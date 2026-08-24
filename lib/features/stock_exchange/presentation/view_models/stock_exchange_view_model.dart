import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:green_warrior_app/core/result/app_result.dart';
import 'package:green_warrior_app/features/stock_exchange/domain/entities/nursery_dashboard.dart';
import 'package:green_warrior_app/features/stock_exchange/domain/entities/plant_category.dart';
import 'package:green_warrior_app/features/stock_exchange/domain/entities/plant_listing.dart';
import 'package:green_warrior_app/features/stock_exchange/domain/entities/plant_request_suggestion.dart';
import 'package:green_warrior_app/features/stock_exchange/domain/entities/stock_request.dart';
import 'package:green_warrior_app/features/stock_exchange/presentation/state/stock_exchange_state.dart';
import 'package:green_warrior_app/features/stock_exchange/presentation/view_models/stock_exchange_dependencies.dart';

final stockExchangeViewModelProvider =
    NotifierProvider<StockExchangeViewModel, StockExchangeState>(
      StockExchangeViewModel.new,
    );

class StockExchangeViewModel extends Notifier<StockExchangeState> {
  static const int _inventoryPageSize = 20;
  static const int _myInventoryPageSize = 50;
  static const int _stockRequestSuggestionLimit = 10;
  static const Duration _stockRequestSuggestionDebounce = Duration(
    milliseconds: 320,
  );

  Timer? _stockRequestSuggestionTimer;
  int _stockRequestSuggestionSerial = 0;

  @override
  StockExchangeState build() {
    ref.onDispose(() => _stockRequestSuggestionTimer?.cancel());
    return const StockExchangeState();
  }

  Future<void> load() async {
    state = state.copyWith(status: StockExchangeStatus.loading);
    final repository = ref.read(stockExchangeRepositoryProvider);
    final dashboardResult = await repository.loadDashboard();

    if (dashboardResult is AppFailureResult<NurseryDashboard>) {
      state = state.copyWith(
        status: StockExchangeStatus.failure,
        errorMessage: dashboardResult.failure.message,
      );
      return;
    }

    state = state.copyWith(
      status: StockExchangeStatus.ready,
      dashboard: (dashboardResult as AppSuccess<NurseryDashboard>).value,
    );
  }

  Future<void> loadInventory({
    bool force = false,
    bool loadMore = false,
    String search = '',
    Set<PlantCategory> categories = const <PlantCategory>{},
    bool availableOnly = true,
  }) async {
    final normalizedSearch = search.trim();
    final normalizedCategories = Set<PlantCategory>.unmodifiable(
      categories.where((category) => category != PlantCategory.all),
    );
    final filtersChanged =
        normalizedSearch != state.inventorySearch ||
        normalizedCategories.length != state.inventoryCategories.length ||
        !normalizedCategories.containsAll(state.inventoryCategories) ||
        availableOnly != state.inventoryAvailableOnly;

    if (loadMore) {
      if (!state.inventoryLoaded ||
          state.inventoryLoadingMore ||
          !state.inventoryHasNext) {
        return;
      }
    } else if (state.inventoryLoaded && !force && !filtersChanged) {
      return;
    }

    final nextPage = loadMore ? state.inventoryPage + 1 : 0;
    state = state.copyWith(
      inventoryLoadingMore: loadMore,
      inventoryLoaded: loadMore ? state.inventoryLoaded : false,
      inventorySearch: normalizedSearch,
      inventoryCategories: normalizedCategories,
      inventoryAvailableOnly: availableOnly,
    );
    final result = await ref
        .read(stockExchangeRepositoryProvider)
        .loadInventory(
          page: nextPage,
          size: _inventoryPageSize,
          search: normalizedSearch,
          categories: normalizedCategories,
          availableOnly: availableOnly,
        );
    state = result.when(
      success: (page) => state.copyWith(
        status: StockExchangeStatus.ready,
        inventory: loadMore
            ? <PlantListing>[...state.inventory, ...page.items]
            : page.items,
        inventoryLoaded: true,
        inventoryLoadingMore: false,
        inventoryPage: page.page,
        inventoryHasNext: page.hasNext,
      ),
      failure: (failure) => state.copyWith(
        status: StockExchangeStatus.ready,
        inventoryLoaded: loadMore ? state.inventoryLoaded : true,
        inventoryLoadingMore: false,
        errorMessage: failure.message,
      ),
    );
  }

  Future<void> loadMyInventory({
    bool force = false,
    bool loadMore = false,
  }) async {
    if (loadMore) {
      if (!state.myInventoryLoaded ||
          state.myInventoryLoadingMore ||
          !state.myInventoryHasNext) {
        return;
      }
    } else if (state.myInventoryLoaded && !force) {
      return;
    }

    final nextPage = loadMore ? state.myInventoryPage + 1 : 0;
    state = state.copyWith(
      myInventoryLoadingMore: loadMore,
      myInventoryLoaded: loadMore ? state.myInventoryLoaded : false,
    );
    final result = await ref
        .read(stockExchangeRepositoryProvider)
        .loadMyInventory(page: nextPage, size: _myInventoryPageSize);
    state = result.when(
      success: (page) => state.copyWith(
        status: StockExchangeStatus.ready,
        myInventory: loadMore
            ? <PlantListing>[...state.myInventory, ...page.items]
            : page.items,
        myInventoryLoaded: true,
        myInventoryLoadingMore: false,
        myInventoryPage: page.page,
        myInventoryHasNext: page.hasNext,
      ),
      failure: (failure) => state.copyWith(
        status: StockExchangeStatus.ready,
        myInventoryLoaded: loadMore ? state.myInventoryLoaded : true,
        myInventoryLoadingMore: false,
        errorMessage: failure.message,
      ),
    );
  }

  void selectListing(PlantListing listing) {
    state = state.copyWith(selectedListing: listing);
  }

  void clearSelectedListing() {
    state = state.copyWith(clearSelectedListing: true);
  }

  void clearSubmittedRequest() {
    state = state.copyWith(clearSubmittedRequest: true);
  }

  Future<void> loadRequests({bool force = false}) async {
    if (state.requestsLoaded && !force) {
      return;
    }
    final result = await ref
        .read(stockExchangeRepositoryProvider)
        .loadRequests();
    state = result.when(
      success: (requests) => state.copyWith(
        status: StockExchangeStatus.ready,
        requests: requests,
        requestsLoaded: true,
      ),
      failure: (failure) => state.copyWith(
        status: StockExchangeStatus.ready,
        errorMessage: failure.message,
      ),
    );
  }

  void searchStockRequestSuggestions({
    required String query,
    required PlantCategory category,
  }) {
    final normalizedQuery = query.trim();
    _stockRequestSuggestionTimer?.cancel();
    _stockRequestSuggestionSerial++;

    if (normalizedQuery.length < 2) {
      state = state.copyWith(
        stockRequestSuggestionQuery: normalizedQuery,
        stockRequestSuggestions: const <PlantRequestSuggestion>[],
        stockRequestSuggestionsLoading: false,
      );
      return;
    }

    state = state.copyWith(
      stockRequestSuggestionQuery: normalizedQuery,
      stockRequestSuggestions: const <PlantRequestSuggestion>[],
      stockRequestSuggestionsLoading: true,
    );
    final requestSerial = _stockRequestSuggestionSerial;
    _stockRequestSuggestionTimer = Timer(_stockRequestSuggestionDebounce, () {
      unawaited(
        _loadStockRequestSuggestions(
          query: normalizedQuery,
          category: category,
          requestSerial: requestSerial,
        ),
      );
    });
  }

  void clearStockRequestSuggestions() {
    _stockRequestSuggestionTimer?.cancel();
    _stockRequestSuggestionSerial++;
    state = state.copyWith(
      stockRequestSuggestions: const <PlantRequestSuggestion>[],
      stockRequestSuggestionQuery: '',
      stockRequestSuggestionsLoading: false,
    );
  }

  Future<void> _loadStockRequestSuggestions({
    required String query,
    required PlantCategory category,
    required int requestSerial,
  }) async {
    final result = await ref
        .read(stockExchangeRepositoryProvider)
        .loadStockRequestSuggestions(
          query: query,
          category: category,
          limit: _stockRequestSuggestionLimit,
        );
    if (requestSerial != _stockRequestSuggestionSerial ||
        query != state.stockRequestSuggestionQuery) {
      return;
    }
    state = result.when(
      success: (suggestions) => state.copyWith(
        stockRequestSuggestions: suggestions,
        stockRequestSuggestionsLoading: false,
      ),
      failure: (failure) => state.copyWith(
        stockRequestSuggestions: const <PlantRequestSuggestion>[],
        stockRequestSuggestionsLoading: false,
        errorMessage: failure.message,
      ),
    );
  }

  Future<bool> createInventoryListing({
    required String plantName,
    required PlantCategory category,
    required int availableQuantity,
    String? commonNameAr,
    String? specification,
    double? wholesalePriceAed,
    String? notes,
    List<String> photoPaths = const <String>[],
  }) async {
    state = state.copyWith(status: StockExchangeStatus.submitting);
    final result = await ref
        .read(stockExchangeRepositoryProvider)
        .createInventoryListing(
          plantName: plantName,
          commonNameAr: commonNameAr,
          category: category,
          specification: specification,
          availableQuantity: availableQuantity,
          wholesalePriceAed: wholesalePriceAed,
          notes: notes,
          photoPaths: photoPaths,
        );
    if (result is AppFailureResult<PlantListing>) {
      state = state.copyWith(
        status: StockExchangeStatus.ready,
        errorMessage: result.failure.message,
      );
      return false;
    }
    final listing = (result as AppSuccess<PlantListing>).value;
    state = state.copyWith(
      status: StockExchangeStatus.ready,
      myInventory: <PlantListing>[listing, ...state.myInventory],
      myInventoryLoaded: true,
    );
    return true;
  }

  Future<bool> updateInventoryListing({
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
    state = state.copyWith(status: StockExchangeStatus.submitting);
    final result = await ref
        .read(stockExchangeRepositoryProvider)
        .updateInventoryListing(
          listingId: listingId,
          plantName: plantName,
          commonNameAr: commonNameAr,
          category: category,
          specification: specification,
          availableQuantity: availableQuantity,
          wholesalePriceAed: wholesalePriceAed,
          notes: notes,
          photoPaths: photoPaths,
        );
    if (result is AppFailureResult<PlantListing>) {
      state = state.copyWith(
        status: StockExchangeStatus.ready,
        errorMessage: result.failure.message,
      );
      return false;
    }
    final updated = (result as AppSuccess<PlantListing>).value;
    state = state.copyWith(
      status: StockExchangeStatus.ready,
      myInventory: state.myInventory
          .map((listing) => listing.id == updated.id ? updated : listing)
          .toList(),
      myInventoryLoaded: true,
    );
    return true;
  }

  Future<bool> updateInventoryQuantities(Map<String, int> quantities) async {
    final currentById = <String, PlantListing>{
      for (final listing in state.myInventory) listing.id: listing,
    };
    final changed = quantities.entries.where((entry) {
      return currentById[entry.key]?.availableQuantity != entry.value;
    }).toList();
    if (changed.isEmpty) {
      return true;
    }

    state = state.copyWith(status: StockExchangeStatus.submitting);
    final repository = ref.read(stockExchangeRepositoryProvider);
    final updatedListings = <PlantListing>[];
    for (final entry in changed) {
      final listing = currentById[entry.key];
      if (listing == null) {
        continue;
      }
      final result = await repository.updateInventoryListing(
        listingId: listing.id,
        plantName: listing.plantName,
        commonNameAr: listing.commonNameAr,
        category: listing.category,
        specification: listing.specification,
        availableQuantity: entry.value,
        wholesalePriceAed: listing.wholesalePriceAed,
        notes: listing.notes,
      );
      if (result is AppFailureResult<PlantListing>) {
        state = state.copyWith(
          status: StockExchangeStatus.ready,
          errorMessage: result.failure.message,
        );
        return false;
      }
      updatedListings.add((result as AppSuccess<PlantListing>).value);
    }

    final updatedById = <String, PlantListing>{
      for (final listing in updatedListings) listing.id: listing,
    };
    state = state.copyWith(
      status: StockExchangeStatus.ready,
      myInventory: state.myInventory
          .map((listing) => updatedById[listing.id] ?? listing)
          .toList(),
      myInventoryLoaded: true,
    );
    return true;
  }

  Future<bool> createStockRequest({
    required String plantName,
    required PlantCategory category,
    required int quantity,
    String? specification,
    DateTime? requiredBy,
    String? deliveryNote,
    String? notes,
    String? referencePhotoPath,
  }) async {
    if (requiredBy != null && !_isFutureRequestDate(requiredBy)) {
      state = state.copyWith(
        status: StockExchangeStatus.ready,
        errorMessage: 'Required by date must be tomorrow or later.',
      );
      return false;
    }

    state = state.copyWith(status: StockExchangeStatus.submitting);
    final result = await ref
        .read(stockExchangeRepositoryProvider)
        .createStockRequest(
          plantName: plantName,
          category: category,
          specification: specification,
          quantity: quantity,
          requiredBy: requiredBy,
          deliveryNote: deliveryNote,
          notes: notes,
          referencePhotoPath: referencePhotoPath,
        );
    if (result is AppFailureResult<StockRequest>) {
      state = state.copyWith(
        status: StockExchangeStatus.ready,
        errorMessage: result.failure.message,
      );
      return false;
    }
    final request = (result as AppSuccess<StockRequest>).value;
    final dashboard = state.dashboard;
    final activity = NurseryDashboardActivity(
      id: request.id,
      plantName: request.plantName,
      category: request.category,
      specification: request.specification,
      status: request.status,
    );
    state = state.copyWith(
      status: StockExchangeStatus.ready,
      requests: <StockRequest>[request, ...state.requests],
      requestsLoaded: true,
      submittedRequest: request,
      dashboard: dashboard?.copyWith(
        openRequestCount: dashboard.openRequestCount + 1,
        recentActivity: <NurseryDashboardActivity>[
          activity,
          ...dashboard.recentActivity,
        ].take(3).toList(),
      ),
    );
    return true;
  }

  bool _isFutureRequestDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final selectedDate = DateTime(date.year, date.month, date.day);
    return selectedDate.isAfter(today);
  }

  Future<void> selectRequest(String requestId) async {
    state = state.copyWith(
      selectedRequest: _findRequest(state.requests, requestId),
    );
    final result = await ref
        .read(stockExchangeRepositoryProvider)
        .loadRequestDetail(requestId);
    if (result is AppSuccess<StockRequest>) {
      state = state.copyWith(selectedRequest: result.value);
    } else if (result is AppFailureResult<StockRequest>) {
      state = state.copyWith(errorMessage: result.failure.message);
    }
  }

  void clearSelectedRequest() {
    state = state.copyWith(clearSelectedRequest: true);
  }

  Future<bool> confirmReceived(String requestId) async {
    state = state.copyWith(status: StockExchangeStatus.submitting);
    final result = await ref
        .read(stockExchangeRepositoryProvider)
        .confirmReceived(requestId);
    return _handleRequestMutation(result);
  }

  Future<bool> reportIssue(String requestId, {String? notes}) async {
    state = state.copyWith(status: StockExchangeStatus.submitting);
    final result = await ref
        .read(stockExchangeRepositoryProvider)
        .reportIssue(requestId: requestId, notes: notes);
    return _handleRequestMutation(result);
  }

  bool _handleRequestMutation(AppResult<StockRequest> result) {
    if (result is AppFailureResult<StockRequest>) {
      state = state.copyWith(
        status: StockExchangeStatus.ready,
        errorMessage: result.failure.message,
      );
      return false;
    }
    final request = (result as AppSuccess<StockRequest>).value;
    state = state.copyWith(
      status: StockExchangeStatus.ready,
      selectedRequest: request,
      requests: state.requests
          .map((item) => item.id == request.id ? request : item)
          .toList(),
    );
    return true;
  }

  StockRequest? _findRequest(List<StockRequest> requests, String requestId) {
    for (final request in requests) {
      if (request.id == requestId) {
        return request;
      }
    }
    return null;
  }
}
