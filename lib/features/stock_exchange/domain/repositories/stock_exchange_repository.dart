import 'package:green_warrior_app/core/result/app_result.dart';
import 'package:green_warrior_app/features/stock_exchange/domain/entities/nursery_dashboard.dart';
import 'package:green_warrior_app/features/stock_exchange/domain/entities/paginated_page.dart';
import 'package:green_warrior_app/features/stock_exchange/domain/entities/plant_category.dart';
import 'package:green_warrior_app/features/stock_exchange/domain/entities/plant_listing.dart';
import 'package:green_warrior_app/features/stock_exchange/domain/entities/plant_request_suggestion.dart';
import 'package:green_warrior_app/features/stock_exchange/domain/entities/stock_request.dart';

abstract interface class StockExchangeRepository {
  Future<AppResult<NurseryDashboard>> loadDashboard();

  Future<AppResult<PaginatedPage<PlantListing>>> loadInventory({
    required int page,
    required int size,
    String? search,
    Set<PlantCategory> categories,
    bool availableOnly,
  });

  Future<AppResult<PaginatedPage<PlantListing>>> loadMyInventory({
    required int page,
    required int size,
  });

  Future<AppResult<List<StockRequest>>> loadRequests();

  Future<AppResult<List<PlantRequestSuggestion>>> loadStockRequestSuggestions({
    required String query,
    PlantCategory? category,
    int limit,
  });

  Future<AppResult<StockRequest>> loadRequestDetail(String requestId);

  Future<AppResult<StockRequest>> confirmReceived(String requestId);

  Future<AppResult<StockRequest>> reportIssue({
    required String requestId,
    String? notes,
  });

  Future<AppResult<PlantListing>> createInventoryListing({
    required String plantName,
    required PlantCategory category,
    required int availableQuantity,
    String? commonNameAr,
    String? specification,
    double? wholesalePriceAed,
    String? notes,
    List<String> photoPaths,
  });

  Future<AppResult<PlantListing>> updateInventoryListing({
    required String listingId,
    required String plantName,
    required PlantCategory category,
    required int availableQuantity,
    String? commonNameAr,
    String? specification,
    double? wholesalePriceAed,
    String? notes,
    List<String> photoPaths,
  });

  Future<AppResult<StockRequest>> createStockRequest({
    required String plantName,
    required PlantCategory category,
    required int quantity,
    String? specification,
    DateTime? requiredBy,
    String? deliveryNote,
    String? notes,
    String? referencePhotoPath,
  });
}
