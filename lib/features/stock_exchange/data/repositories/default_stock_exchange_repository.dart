import 'package:dio/dio.dart';
import 'package:green_warrior_app/core/errors/app_failure.dart';
import 'package:green_warrior_app/core/network/api_client.dart';
import 'package:green_warrior_app/core/network/network_failure_mapper.dart';
import 'package:green_warrior_app/core/result/app_result.dart';
import 'package:green_warrior_app/features/stock_exchange/data/dto/plant_request_suggestion_dto.dart';
import 'package:green_warrior_app/features/stock_exchange/data/dto/plant_listing_dto.dart';
import 'package:green_warrior_app/features/stock_exchange/data/dto/nursery_dashboard_dto.dart';
import 'package:green_warrior_app/features/stock_exchange/domain/entities/paginated_page.dart';
import 'package:green_warrior_app/features/stock_exchange/domain/entities/plant_category.dart';
import 'package:green_warrior_app/features/stock_exchange/domain/entities/nursery_dashboard.dart';
import 'package:green_warrior_app/features/stock_exchange/data/dto/stock_request_dto.dart';
import 'package:green_warrior_app/features/stock_exchange/domain/entities/plant_listing.dart';
import 'package:green_warrior_app/features/stock_exchange/domain/entities/plant_request_suggestion.dart';
import 'package:green_warrior_app/features/stock_exchange/domain/entities/stock_request.dart';
import 'package:green_warrior_app/features/stock_exchange/domain/repositories/stock_exchange_repository.dart';

final class DefaultStockExchangeRepository implements StockExchangeRepository {
  const DefaultStockExchangeRepository({required ApiClient apiClient})
    : _apiClient = apiClient;

  final ApiClient _apiClient;

  @override
  Future<AppResult<NurseryDashboard>> loadDashboard() async {
    try {
      final response = await _apiClient.dio.get<Map<String, Object?>>(
        '/api/v1/nursery/dashboard',
      );
      return AppSuccess<NurseryDashboard>(
        NurseryDashboardDto.fromJson(response.data!).toDomain(),
      );
    } on DioException catch (exception) {
      return AppFailureResult<NurseryDashboard>(_mapFailure(exception));
    }
  }

  @override
  Future<AppResult<PaginatedPage<PlantListing>>> loadInventory({
    required int page,
    required int size,
    String? search,
    Set<PlantCategory> categories = const <PlantCategory>{},
    bool availableOnly = true,
  }) async {
    try {
      final selectedCategories = categories
          .where((category) => category != PlantCategory.all)
          .map((category) => category.apiValue)
          .toList();
      final response = await _apiClient.dio.get<Map<String, Object?>>(
        '/api/v1/nursery/network-inventory',
        queryParameters: <String, Object?>{
          'page': page,
          'size': size,
          if (search != null && search.trim().isNotEmpty)
            'search': search.trim(),
          if (selectedCategories.isNotEmpty) 'categories': selectedCategories,
          'availableOnly': availableOnly,
        },
      );
      final pageData = response.data!;
      final items = _items(pageData)
          .map(
            (json) => PlantListingDto.fromJsonWithBaseUrl(
              json,
              Uri.parse(_apiClient.dio.options.baseUrl),
            ),
          )
          .map((dto) => dto.toDomain())
          .toList();
      return AppSuccess<PaginatedPage<PlantListing>>(
        PaginatedPage<PlantListing>(
          items: items,
          page: pageData['page'] as int? ?? page,
          size: pageData['size'] as int? ?? size,
          totalItems: (pageData['totalItems'] as num?)?.toInt() ?? items.length,
          totalPages: pageData['totalPages'] as int? ?? 1,
          hasNext: pageData['hasNext'] as bool? ?? false,
        ),
      );
    } on DioException catch (exception) {
      return AppFailureResult<PaginatedPage<PlantListing>>(
        _mapFailure(exception),
      );
    }
  }

  @override
  Future<AppResult<PaginatedPage<PlantListing>>> loadMyInventory({
    required int page,
    required int size,
  }) async {
    try {
      final response = await _apiClient.dio.get<Map<String, Object?>>(
        '/api/v1/nursery/inventory',
        queryParameters: <String, Object?>{'page': page, 'size': size},
      );
      final pageData = response.data!;
      final items = _items(pageData)
          .map(
            (json) => PlantListingDto.fromJsonWithBaseUrl(
              json,
              Uri.parse(_apiClient.dio.options.baseUrl),
            ),
          )
          .map((dto) => dto.toDomain())
          .toList();
      return AppSuccess<PaginatedPage<PlantListing>>(
        PaginatedPage<PlantListing>(
          items: items,
          page: pageData['page'] as int? ?? page,
          size: pageData['size'] as int? ?? size,
          totalItems: (pageData['totalItems'] as num?)?.toInt() ?? items.length,
          totalPages: pageData['totalPages'] as int? ?? 1,
          hasNext: pageData['hasNext'] as bool? ?? false,
        ),
      );
    } on DioException catch (exception) {
      return AppFailureResult<PaginatedPage<PlantListing>>(
        _mapFailure(exception),
      );
    }
  }

  @override
  Future<AppResult<List<StockRequest>>> loadRequests() async {
    try {
      final response = await _apiClient.dio.get<Map<String, Object?>>(
        '/api/v1/nursery/stock-requests',
        queryParameters: const <String, Object?>{'page': 0, 'size': 30},
      );
      return AppSuccess<List<StockRequest>>(
        _items(response.data!)
            .map(
              (json) => StockRequestDto.fromJsonWithBaseUrl(
                json,
                Uri.parse(_apiClient.dio.options.baseUrl),
              ),
            )
            .map((dto) => dto.toDomain())
            .toList(),
      );
    } on DioException catch (exception) {
      return AppFailureResult<List<StockRequest>>(_mapFailure(exception));
    }
  }

  @override
  Future<AppResult<List<PlantRequestSuggestion>>> loadStockRequestSuggestions({
    required String query,
    PlantCategory? category,
    int limit = 10,
  }) async {
    try {
      final response = await _apiClient.dio.get<List<Object?>>(
        '/api/v1/nursery/stock-request-suggestions',
        queryParameters: <String, Object?>{
          'q': query.trim(),
          if (category != null && category != PlantCategory.all)
            'category': category.apiValue,
          'limit': limit,
        },
      );
      final data = response.data ?? const <Object?>[];
      return AppSuccess<List<PlantRequestSuggestion>>(
        data
            .whereType<Map<String, Object?>>()
            .map(PlantRequestSuggestionDto.fromJson)
            .map((dto) => dto.toDomain())
            .toList(),
      );
    } on DioException catch (exception) {
      return AppFailureResult<List<PlantRequestSuggestion>>(
        _mapFailure(exception),
      );
    }
  }

  @override
  Future<AppResult<StockRequest>> loadRequestDetail(String requestId) async {
    try {
      final response = await _apiClient.dio.get<Map<String, Object?>>(
        '/api/v1/nursery/stock-requests/$requestId',
      );
      return AppSuccess<StockRequest>(
        StockRequestDto.fromJsonWithBaseUrl(
          response.data!,
          Uri.parse(_apiClient.dio.options.baseUrl),
        ).toDomain(),
      );
    } on DioException catch (exception) {
      return AppFailureResult<StockRequest>(_mapFailure(exception));
    }
  }

  @override
  Future<AppResult<StockRequest>> confirmReceived(String requestId) async {
    try {
      final response = await _apiClient.dio.post<Map<String, Object?>>(
        '/api/v1/nursery/stock-requests/$requestId/confirm-received',
      );
      return AppSuccess<StockRequest>(
        StockRequestDto.fromJsonWithBaseUrl(
          response.data!,
          Uri.parse(_apiClient.dio.options.baseUrl),
        ).toDomain(),
      );
    } on DioException catch (exception) {
      return AppFailureResult<StockRequest>(_mapFailure(exception));
    }
  }

  @override
  Future<AppResult<StockRequest>> reportIssue({
    required String requestId,
    String? notes,
  }) async {
    try {
      final response = await _apiClient.dio.post<Map<String, Object?>>(
        '/api/v1/nursery/stock-requests/$requestId/report-issue',
        queryParameters: notes == null
            ? const <String, Object?>{}
            : <String, Object?>{'notes': notes},
      );
      return AppSuccess<StockRequest>(
        StockRequestDto.fromJsonWithBaseUrl(
          response.data!,
          Uri.parse(_apiClient.dio.options.baseUrl),
        ).toDomain(),
      );
    } on DioException catch (exception) {
      return AppFailureResult<StockRequest>(_mapFailure(exception));
    }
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
    try {
      final response = await _apiClient.dio.post<Map<String, Object?>>(
        '/api/v1/nursery/inventory',
        data: await _formData(
          <String, Object?>{
            'plantName': plantName,
            'commonNameAr': commonNameAr,
            'category': category.apiValue,
            'specification': specification,
            'availableQuantity': availableQuantity,
            'wholesalePriceAed': wholesalePriceAed,
            'notes': notes,
          },
          photoFieldName: 'photos',
          photoPaths: photoPaths,
        ),
      );
      return AppSuccess<PlantListing>(
        PlantListingDto.fromJsonWithBaseUrl(
          response.data!,
          Uri.parse(_apiClient.dio.options.baseUrl),
        ).toDomain(),
      );
    } on DioException catch (exception) {
      return AppFailureResult<PlantListing>(_mapFailure(exception));
    }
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
    try {
      final response = await _apiClient.dio.put<Map<String, Object?>>(
        '/api/v1/nursery/inventory/$listingId',
        data: await _formData(
          <String, Object?>{
            'plantName': plantName,
            'commonNameAr': commonNameAr,
            'category': category.apiValue,
            'specification': specification,
            'availableQuantity': availableQuantity,
            'wholesalePriceAed': wholesalePriceAed,
            'notes': notes,
          },
          photoFieldName: 'photos',
          photoPaths: photoPaths,
        ),
      );
      return AppSuccess<PlantListing>(
        PlantListingDto.fromJsonWithBaseUrl(
          response.data!,
          Uri.parse(_apiClient.dio.options.baseUrl),
        ).toDomain(),
      );
    } on DioException catch (exception) {
      return AppFailureResult<PlantListing>(_mapFailure(exception));
    }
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
    try {
      final response = await _apiClient.dio.post<Map<String, Object?>>(
        '/api/v1/nursery/stock-requests',
        data: await _formData(
          <String, Object?>{
            'plantName': plantName,
            'category': category.apiValue,
            'specification': specification,
            'quantity': quantity,
            'requiredBy': requiredBy?.toIso8601String().split('T').first,
            'deliveryNote': deliveryNote,
            'notes': notes,
          },
          photoFieldName: 'referencePhoto',
          photoPath: referencePhotoPath,
        ),
      );
      return AppSuccess<StockRequest>(
        StockRequestDto.fromJsonWithBaseUrl(
          response.data!,
          Uri.parse(_apiClient.dio.options.baseUrl),
        ).toDomain(),
      );
    } on DioException catch (exception) {
      return AppFailureResult<StockRequest>(_mapFailure(exception));
    }
  }

  List<Map<String, Object?>> _items(Map<String, Object?> json) {
    final items = json['items'];
    if (items is! List<Object?>) {
      return const <Map<String, Object?>>[];
    }
    return items.whereType<Map<String, Object?>>().toList();
  }

  Future<FormData> _formData(
    Map<String, Object?> fields, {
    required String photoFieldName,
    List<String> photoPaths = const <String>[],
    String? photoPath,
  }) async {
    final map = <String, Object?>{
      for (final entry in fields.entries)
        if (entry.value != null) entry.key: entry.value,
    };
    for (final path in photoPaths) {
      map.putIfAbsent(photoFieldName, () => <MultipartFile>[]);
      (map[photoFieldName] as List<MultipartFile>).add(
        await MultipartFile.fromFile(path),
      );
    }
    if (photoPath != null && photoPaths.isEmpty) {
      map[photoFieldName] = await MultipartFile.fromFile(photoPath);
    }
    return FormData.fromMap(map);
  }

  AppFailure _mapFailure(DioException exception) {
    final mapped = NetworkFailureMapper.fromDioException(exception);
    final data = exception.response?.data;
    if (data is Map<String, Object?>) {
      final message = data['message'];
      if (message is String && message.isNotEmpty) {
        return ValidationFailure(message: message, cause: exception);
      }
    }
    return mapped;
  }
}
