import 'package:dio/dio.dart';
import 'package:green_warrior_app/core/errors/app_failure.dart';
import 'package:green_warrior_app/core/network/api_client.dart';
import 'package:green_warrior_app/core/network/network_failure_mapper.dart';
import 'package:green_warrior_app/core/result/app_result.dart';
import 'package:green_warrior_app/features/admin_accounts/data/dto/admin_dashboard_dto.dart';
import 'package:green_warrior_app/features/admin_accounts/data/dto/admin_match_candidate_dto.dart';
import 'package:green_warrior_app/features/admin_accounts/data/dto/admin_nursery_detail_dto.dart';
import 'package:green_warrior_app/features/admin_accounts/data/dto/admin_nursery_summary_dto.dart';
import 'package:green_warrior_app/features/admin_accounts/data/dto/admin_plant_listing_dto.dart';
import 'package:green_warrior_app/features/admin_accounts/data/dto/admin_stock_request_dto.dart';
import 'package:green_warrior_app/features/admin_accounts/data/dto/admin_stock_request_match_dto.dart';
import 'package:green_warrior_app/features/admin_accounts/data/dto/nursery_account_request_dto.dart';
import 'package:green_warrior_app/features/admin_accounts/domain/entities/admin_match_candidate.dart';
import 'package:green_warrior_app/features/admin_accounts/domain/entities/admin_nursery_summary.dart';
import 'package:green_warrior_app/features/admin_accounts/domain/entities/admin_nursery_detail.dart';
import 'package:green_warrior_app/features/admin_accounts/domain/entities/admin_dashboard.dart';
import 'package:green_warrior_app/features/admin_accounts/domain/entities/admin_plant_listing.dart';
import 'package:green_warrior_app/features/admin_accounts/domain/entities/admin_stock_match_line.dart';
import 'package:green_warrior_app/features/admin_accounts/domain/entities/admin_stock_request.dart';
import 'package:green_warrior_app/features/admin_accounts/domain/entities/admin_stock_request_match.dart';
import 'package:green_warrior_app/features/admin_accounts/domain/entities/nursery_account_request.dart';
import 'package:green_warrior_app/features/admin_accounts/domain/repositories/admin_accounts_repository.dart';

final class DefaultAdminAccountsRepository implements AdminAccountsRepository {
  const DefaultAdminAccountsRepository({required ApiClient apiClient})
    : _apiClient = apiClient;

  final ApiClient _apiClient;

  @override
  Future<AppResult<AdminDashboard>> loadDashboard() async {
    try {
      final response = await _apiClient.dio.get<Map<String, Object?>>(
        '/api/v1/admin/dashboard',
      );
      return AppSuccess<AdminDashboard>(
        AdminDashboardDto.fromJsonWithBaseUrl(
          response.data ?? const <String, Object?>{},
          Uri.parse(_apiClient.dio.options.baseUrl),
        ).toDomain(),
      );
    } on DioException catch (exception) {
      return AppFailureResult<AdminDashboard>(_mapFailure(exception));
    } on Object catch (exception) {
      return AppFailureResult<AdminDashboard>(
        UnexpectedFailure(
          message: 'Could not read the dashboard response.',
          cause: exception,
        ),
      );
    }
  }

  @override
  Future<AppResult<List<NurseryAccountRequest>>> loadPendingNurseries() async {
    try {
      final response = await _apiClient.dio.get<Map<String, Object?>>(
        '/api/v1/admin/account-requests/nurseries',
        queryParameters: const <String, Object?>{'page': 0, 'size': 30},
      );
      return AppSuccess<List<NurseryAccountRequest>>(
        _items(response.data!)
            .map(NurseryAccountRequestDto.fromJson)
            .map((dto) => dto.toDomain())
            .toList(),
      );
    } on DioException catch (exception) {
      return AppFailureResult<List<NurseryAccountRequest>>(
        _mapFailure(exception),
      );
    }
  }

  @override
  Future<AppResult<List<AdminPlantListing>>> loadPlantInventory() async {
    try {
      final inventory = <AdminPlantListing>[];
      var page = 0;
      var hasNext = true;
      while (hasNext) {
        final response = await _apiClient.dio.get<Map<String, Object?>>(
          '/api/v1/admin/inventory',
          queryParameters: <String, Object?>{'page': page, 'size': 100},
        );
        final responseData = response.data!;
        inventory.addAll(
          _items(responseData)
              .map(
                (json) => AdminPlantListingDto.fromJsonWithBaseUrl(
                  json,
                  Uri.parse(_apiClient.dio.options.baseUrl),
                ),
              )
              .map((dto) => dto.toDomain()),
        );
        hasNext = responseData['hasNext'] == true;
        page += 1;
      }
      return AppSuccess<List<AdminPlantListing>>(
        List<AdminPlantListing>.unmodifiable(inventory),
      );
    } on DioException catch (exception) {
      return AppFailureResult<List<AdminPlantListing>>(_mapFailure(exception));
    }
  }

  @override
  Future<AppResult<AdminPlantListing>> loadPlantDetail(String plantId) async {
    try {
      final response = await _apiClient.dio.get<Map<String, Object?>>(
        '/api/v1/admin/inventory/$plantId',
      );
      return AppSuccess<AdminPlantListing>(
        AdminPlantListingDto.fromJsonWithBaseUrl(
          response.data!,
          Uri.parse(_apiClient.dio.options.baseUrl),
        ).toDomain(),
      );
    } on DioException catch (exception) {
      return AppFailureResult<AdminPlantListing>(_mapFailure(exception));
    }
  }

  @override
  Future<AppResult<AdminPlantListing>> approvePlantListing(String plantId) {
    return _listingDecision(plantId, 'approve');
  }

  @override
  Future<AppResult<AdminPlantListing>> rejectPlantListing(String plantId) {
    return _listingDecision(plantId, 'reject');
  }

  Future<AppResult<AdminPlantListing>> _listingDecision(
    String plantId,
    String action,
  ) async {
    try {
      final response = await _apiClient.dio.post<Map<String, Object?>>(
        '/api/v1/admin/inventory/$plantId/$action',
      );
      return AppSuccess<AdminPlantListing>(
        AdminPlantListingDto.fromJsonWithBaseUrl(
          response.data!,
          Uri.parse(_apiClient.dio.options.baseUrl),
        ).toDomain(),
      );
    } on DioException catch (exception) {
      return AppFailureResult<AdminPlantListing>(_mapFailure(exception));
    }
  }

  @override
  Future<AppResult<List<AdminStockRequest>>> loadStockRequests() async {
    try {
      final response = await _apiClient.dio.get<Map<String, Object?>>(
        '/api/v1/admin/stock-requests',
        queryParameters: const <String, Object?>{'page': 0, 'size': 50},
      );
      return AppSuccess<List<AdminStockRequest>>(
        _items(response.data!)
            .map(
              (json) => AdminStockRequestDto.fromJsonWithBaseUrl(
                json,
                Uri.parse(_apiClient.dio.options.baseUrl),
              ),
            )
            .map((dto) => dto.toDomain())
            .toList(),
      );
    } on DioException catch (exception) {
      return AppFailureResult<List<AdminStockRequest>>(_mapFailure(exception));
    }
  }

  @override
  Future<AppResult<AdminStockRequest>> loadStockRequestDetail(
    String requestId,
  ) async {
    try {
      final response = await _apiClient.dio.get<Map<String, Object?>>(
        '/api/v1/admin/stock-requests/$requestId',
      );
      return AppSuccess<AdminStockRequest>(
        AdminStockRequestDto.fromJsonWithBaseUrl(
          response.data!,
          Uri.parse(_apiClient.dio.options.baseUrl),
        ).toDomain(),
      );
    } on DioException catch (exception) {
      return AppFailureResult<AdminStockRequest>(_mapFailure(exception));
    }
  }

  @override
  Future<AppResult<List<AdminMatchCandidate>>> loadMatchCandidates(
    String requestId,
  ) async {
    try {
      final response = await _apiClient.dio.get<List<Object?>>(
        '/api/v1/admin/stock-requests/$requestId/candidates',
      );
      return AppSuccess<List<AdminMatchCandidate>>(
        response.data!
            .whereType<Map<String, Object?>>()
            .map(
              (json) => AdminMatchCandidateDto.fromJsonWithBaseUrl(
                json,
                Uri.parse(_apiClient.dio.options.baseUrl),
              ),
            )
            .map((dto) => dto.toDomain())
            .toList(),
      );
    } on DioException catch (exception) {
      return AppFailureResult<List<AdminMatchCandidate>>(
        _mapFailure(exception),
      );
    }
  }

  @override
  Future<AppResult<List<AdminStockRequestMatch>>> matchStockRequest(
    String requestId,
    List<AdminStockMatchLine> matches,
  ) async {
    try {
      final response = await _apiClient.dio.post<List<Object?>>(
        '/api/v1/admin/stock-requests/$requestId/matches',
        data: <String, Object?>{
          'matches': matches
              .map(
                (match) => <String, Object?>{
                  'listingId': match.listingId,
                  'quantity': match.quantity,
                },
              )
              .toList(),
        },
      );
      return AppSuccess<List<AdminStockRequestMatch>>(
        response.data!
            .whereType<Map<String, Object?>>()
            .map(AdminStockRequestMatchDto.fromJson)
            .map((dto) => dto.toDomain())
            .toList(),
      );
    } on DioException catch (exception) {
      return AppFailureResult<List<AdminStockRequestMatch>>(
        _mapFailure(exception),
      );
    }
  }

  @override
  Future<AppResult<void>> dispatchStockRequest(String requestId) async {
    try {
      await _apiClient.dio.post<List<Object?>>(
        '/api/v1/admin/stock-requests/$requestId/dispatch',
      );
      return const AppSuccess<void>(null);
    } on DioException catch (exception) {
      return AppFailureResult<void>(_mapFailure(exception));
    }
  }

  @override
  Future<AppResult<List<AdminNurserySummary>>> loadNurseries() async {
    try {
      final response = await _apiClient.dio.get<Map<String, Object?>>(
        '/api/v1/admin/nurseries',
        queryParameters: const <String, Object?>{'page': 0, 'size': 50},
      );
      return AppSuccess<List<AdminNurserySummary>>(
        _items(response.data!)
            .map(AdminNurserySummaryDto.fromJson)
            .map((dto) => dto.toDomain())
            .toList(),
      );
    } on DioException catch (exception) {
      return AppFailureResult<List<AdminNurserySummary>>(
        _mapFailure(exception),
      );
    }
  }

  @override
  Future<AppResult<AdminNurseryDetail>> loadNurseryDetail(
    String nurseryId,
  ) async {
    try {
      final response = await _apiClient.dio.get<Map<String, Object?>>(
        '/api/v1/admin/nurseries/$nurseryId',
      );
      return AppSuccess<AdminNurseryDetail>(
        AdminNurseryDetailDto.fromJsonWithBaseUrl(
          response.data!,
          Uri.parse(_apiClient.dio.options.baseUrl),
        ).toDomain(),
      );
    } on DioException catch (exception) {
      return AppFailureResult<AdminNurseryDetail>(_mapFailure(exception));
    }
  }

  @override
  Future<AppResult<List<AdminPlantListing>>> loadNurseryInventory(
    String nurseryId,
  ) async {
    try {
      final response = await _apiClient.dio.get<Map<String, Object?>>(
        '/api/v1/admin/nurseries/$nurseryId/inventory',
        queryParameters: const <String, Object?>{'page': 0, 'size': 50},
      );
      return AppSuccess<List<AdminPlantListing>>(
        _items(response.data!)
            .map(
              (json) => AdminPlantListingDto.fromJsonWithBaseUrl(
                json,
                Uri.parse(_apiClient.dio.options.baseUrl),
              ),
            )
            .map((dto) => dto.toDomain())
            .toList(),
      );
    } on DioException catch (exception) {
      return AppFailureResult<List<AdminPlantListing>>(_mapFailure(exception));
    }
  }

  @override
  Future<AppResult<NurseryAccountRequest>> approveNursery(String userId) {
    return _decision(userId, 'approve');
  }

  @override
  Future<AppResult<NurseryAccountRequest>> rejectNursery(String userId) {
    return _decision(userId, 'reject');
  }

  Future<AppResult<NurseryAccountRequest>> _decision(
    String userId,
    String action,
  ) async {
    try {
      final response = await _apiClient.dio.post<Map<String, Object?>>(
        '/api/v1/admin/account-requests/nurseries/$userId/$action',
      );
      return AppSuccess<NurseryAccountRequest>(
        NurseryAccountRequestDto.fromJson(response.data!).toDomain(),
      );
    } on DioException catch (exception) {
      return AppFailureResult<NurseryAccountRequest>(_mapFailure(exception));
    }
  }

  List<Map<String, Object?>> _items(Object? json) {
    final items = json is Map
        ? json['items'] ?? json['content'] ?? json['data'] ?? json['results']
        : json;
    if (items is! Iterable) {
      return const <Map<String, Object?>>[];
    }
    return items.map(_jsonMap).whereType<Map<String, Object?>>().toList();
  }

  Map<String, Object?>? _jsonMap(Object? value) {
    if (value is! Map) {
      return null;
    }
    return value.map<String, Object?>(
      (key, value) => MapEntry(key.toString(), value),
    );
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
