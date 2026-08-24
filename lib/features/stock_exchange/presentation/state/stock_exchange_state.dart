import 'package:green_warrior_app/features/stock_exchange/domain/entities/plant_listing.dart';
import 'package:green_warrior_app/features/stock_exchange/domain/entities/nursery_dashboard.dart';
import 'package:green_warrior_app/features/stock_exchange/domain/entities/plant_category.dart';
import 'package:green_warrior_app/features/stock_exchange/domain/entities/plant_request_suggestion.dart';
import 'package:green_warrior_app/features/stock_exchange/domain/entities/stock_request.dart';

enum StockExchangeStatus { initial, loading, ready, submitting, failure }

class StockExchangeState {
  const StockExchangeState({
    this.status = StockExchangeStatus.initial,
    this.inventory = const <PlantListing>[],
    this.myInventory = const <PlantListing>[],
    this.requests = const <StockRequest>[],
    this.dashboard,
    this.selectedListing,
    this.selectedRequest,
    this.submittedRequest,
    this.inventoryLoaded = false,
    this.inventoryLoadingMore = false,
    this.inventoryPage = 0,
    this.inventoryHasNext = false,
    this.inventorySearch = '',
    this.inventoryCategories = const <PlantCategory>{},
    this.inventoryAvailableOnly = true,
    this.stockRequestSuggestions = const <PlantRequestSuggestion>[],
    this.stockRequestSuggestionQuery = '',
    this.stockRequestSuggestionsLoading = false,
    this.myInventoryLoaded = false,
    this.myInventoryLoadingMore = false,
    this.myInventoryPage = 0,
    this.myInventoryHasNext = false,
    this.requestsLoaded = false,
    this.errorMessage,
  });

  final StockExchangeStatus status;
  final List<PlantListing> inventory;
  final List<PlantListing> myInventory;
  final List<StockRequest> requests;
  final NurseryDashboard? dashboard;
  final PlantListing? selectedListing;
  final StockRequest? selectedRequest;
  final StockRequest? submittedRequest;
  final bool inventoryLoaded;
  final bool inventoryLoadingMore;
  final int inventoryPage;
  final bool inventoryHasNext;
  final String inventorySearch;
  final Set<PlantCategory> inventoryCategories;
  final bool inventoryAvailableOnly;
  final List<PlantRequestSuggestion> stockRequestSuggestions;
  final String stockRequestSuggestionQuery;
  final bool stockRequestSuggestionsLoading;
  final bool myInventoryLoaded;
  final bool myInventoryLoadingMore;
  final int myInventoryPage;
  final bool myInventoryHasNext;
  final bool requestsLoaded;
  final String? errorMessage;

  bool get isBusy =>
      status == StockExchangeStatus.loading ||
      status == StockExchangeStatus.submitting;

  StockExchangeState copyWith({
    StockExchangeStatus? status,
    List<PlantListing>? inventory,
    List<PlantListing>? myInventory,
    List<StockRequest>? requests,
    NurseryDashboard? dashboard,
    PlantListing? selectedListing,
    bool clearSelectedListing = false,
    StockRequest? selectedRequest,
    bool clearSelectedRequest = false,
    StockRequest? submittedRequest,
    bool clearSubmittedRequest = false,
    bool? inventoryLoaded,
    bool? inventoryLoadingMore,
    int? inventoryPage,
    bool? inventoryHasNext,
    String? inventorySearch,
    Set<PlantCategory>? inventoryCategories,
    bool? inventoryAvailableOnly,
    List<PlantRequestSuggestion>? stockRequestSuggestions,
    String? stockRequestSuggestionQuery,
    bool? stockRequestSuggestionsLoading,
    bool? myInventoryLoaded,
    bool? myInventoryLoadingMore,
    int? myInventoryPage,
    bool? myInventoryHasNext,
    bool? requestsLoaded,
    String? errorMessage,
  }) {
    return StockExchangeState(
      status: status ?? this.status,
      inventory: inventory ?? this.inventory,
      myInventory: myInventory ?? this.myInventory,
      requests: requests ?? this.requests,
      dashboard: dashboard ?? this.dashboard,
      selectedListing: clearSelectedListing
          ? null
          : selectedListing ?? this.selectedListing,
      selectedRequest: clearSelectedRequest
          ? null
          : selectedRequest ?? this.selectedRequest,
      submittedRequest: clearSubmittedRequest
          ? null
          : submittedRequest ?? this.submittedRequest,
      inventoryLoaded: inventoryLoaded ?? this.inventoryLoaded,
      inventoryLoadingMore: inventoryLoadingMore ?? this.inventoryLoadingMore,
      inventoryPage: inventoryPage ?? this.inventoryPage,
      inventoryHasNext: inventoryHasNext ?? this.inventoryHasNext,
      inventorySearch: inventorySearch ?? this.inventorySearch,
      inventoryCategories: inventoryCategories ?? this.inventoryCategories,
      inventoryAvailableOnly:
          inventoryAvailableOnly ?? this.inventoryAvailableOnly,
      stockRequestSuggestions:
          stockRequestSuggestions ?? this.stockRequestSuggestions,
      stockRequestSuggestionQuery:
          stockRequestSuggestionQuery ?? this.stockRequestSuggestionQuery,
      stockRequestSuggestionsLoading:
          stockRequestSuggestionsLoading ?? this.stockRequestSuggestionsLoading,
      myInventoryLoaded: myInventoryLoaded ?? this.myInventoryLoaded,
      myInventoryLoadingMore:
          myInventoryLoadingMore ?? this.myInventoryLoadingMore,
      myInventoryPage: myInventoryPage ?? this.myInventoryPage,
      myInventoryHasNext: myInventoryHasNext ?? this.myInventoryHasNext,
      requestsLoaded: requestsLoaded ?? this.requestsLoaded,
      errorMessage: errorMessage,
    );
  }
}
