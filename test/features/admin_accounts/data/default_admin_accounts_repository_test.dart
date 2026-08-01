import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:green_warrior_app/core/network/api_client.dart';
import 'package:green_warrior_app/core/result/app_result.dart';
import 'package:green_warrior_app/features/admin_accounts/data/repositories/default_admin_accounts_repository.dart';
import 'package:green_warrior_app/features/admin_accounts/domain/entities/admin_dashboard.dart';
import 'package:green_warrior_app/features/admin_accounts/domain/entities/admin_match_candidate.dart';
import 'package:green_warrior_app/features/admin_accounts/domain/entities/admin_plant_listing.dart';

void main() {
  test('loadDashboard uses one aggregate operator-overview response', () async {
    final apiClient = ApiClient(
      baseUrl: Uri.parse('http://127.0.0.1:8080'),
      enableNetworkLogs: false,
      getAccessToken: () => 'token',
    );
    var calls = 0;
    apiClient.dio.httpClientAdapter = _JsonAdapter((options) {
      calls += 1;
      expect(options.uri.toString(), contains('/api/v1/admin/dashboard'));
      return '''
{
  "openRequestCount": 14,
  "matchingRequestCount": 3,
  "inTransitRequestCount": 7,
  "completedTodayCount": 21,
  "approvalCount": 5,
  "pricesToSetCount": 2,
  "verifiedNurseryCount": 21,
  "totalNurseryCount": 23,
  "recentlyUpdatedNurseryCount": 18,
  "activeDriverCount": 4,
  "priorityRequest": {
    "id": "c04ccef3-ed44-42b7-91a8-a3c9583a0184",
    "plantName": "Date palm",
    "category": "Palms",
    "specification": "60cm",
    "quantity": 4,
    "requiredBy": null,
    "deliveryNote": null,
    "notes": null,
    "referencePhotoUrl": null,
    "status": "NEW",
    "matchedQuantity": 0,
    "createdAt": "2026-07-25T18:00:36.801775Z",
    "requestingNursery": {
      "id": "ff90c83f-3a87-415e-ad98-7b0f2b80e4b9",
      "nurseryName": "Al Manara Nursery",
      "contactPhone": "+971501110101",
      "addressLine": "Street 23, Al Barsha South",
      "city": "Dubai"
    }
  }
}
''';
    });

    final result = await DefaultAdminAccountsRepository(
      apiClient: apiClient,
    ).loadDashboard();

    expect(result, isA<AppSuccess<AdminDashboard>>());
    final dashboard = (result as AppSuccess<AdminDashboard>).value;
    expect(calls, 1);
    expect(dashboard.openRequestCount, 14);
    expect(dashboard.completedTodayCount, 21);
    expect(
      dashboard.priorityRequest?.requestingNursery?.nurseryName,
      'Al Manara Nursery',
    );
  });

  test('loadDashboard tolerates missing aggregate counters', () async {
    final apiClient = ApiClient(
      baseUrl: Uri.parse('http://127.0.0.1:8080'),
      enableNetworkLogs: false,
      getAccessToken: () => 'token',
    );
    apiClient.dio.httpClientAdapter = _JsonAdapter((options) {
      expect(options.uri.toString(), contains('/api/v1/admin/dashboard'));
      return '{}';
    });

    final result = await DefaultAdminAccountsRepository(
      apiClient: apiClient,
    ).loadDashboard();

    expect(result, isA<AppSuccess<AdminDashboard>>());
    final dashboard = (result as AppSuccess<AdminDashboard>).value;
    expect(dashboard.openRequestCount, 0);
    expect(dashboard.matchingRequestCount, 0);
    expect(dashboard.inTransitRequestCount, 0);
    expect(dashboard.completedTodayCount, 0);
    expect(dashboard.approvalCount, 0);
    expect(dashboard.pricesToSetCount, 0);
    expect(dashboard.verifiedNurseryCount, 0);
    expect(dashboard.totalNurseryCount, 0);
    expect(dashboard.recentlyUpdatedNurseryCount, 0);
    expect(dashboard.activeDriverCount, 0);
    expect(dashboard.priorityRequest, isNull);
  });

  test('loadPlantInventory parses paged inventory items', () async {
    final result = await _loadInventoryFromJson('''
{
  "items": [
    ${_plantJson()}
  ],
  "page": 0,
  "size": 50,
  "totalItems": 1,
  "totalPages": 1,
  "hasNext": false
}
''');

    expect(result, isA<AppSuccess<List<AdminPlantListing>>>());
    final listings = (result as AppSuccess<List<AdminPlantListing>>).value;
    expect(listings, hasLength(1));
    expect(listings.single.plantName, 'Bougainvillea');
    expect(listings.single.nursery?.nurseryName, 'Al Barsha Verdant Nursery');
  });

  test('loadPlantInventory parses standard Spring content pages', () async {
    final result = await _loadInventoryFromJson('''
{
  "content": [
    ${_plantJson()}
  ],
  "number": 0,
  "size": 50,
  "totalElements": 1,
  "totalPages": 1
}
''');

    expect(result, isA<AppSuccess<List<AdminPlantListing>>>());
    final listings = (result as AppSuccess<List<AdminPlantListing>>).value;
    expect(listings, hasLength(1));
    expect(listings.single.plantName, 'Bougainvillea');
    expect(listings.single.nursery?.nurseryName, 'Al Barsha Verdant Nursery');
  });

  test('loadPlantInventory loads every available inventory page', () async {
    final apiClient = ApiClient(
      baseUrl: Uri.parse('http://127.0.0.1:8080'),
      enableNetworkLogs: false,
      getAccessToken: () => 'token',
    );
    final requestedPages = <Object?>[];
    apiClient.dio.httpClientAdapter = _JsonAdapter((options) {
      requestedPages.add(options.queryParameters['page']);
      final isFirstPage = options.queryParameters['page'] == 0;
      return '''
{
  "items": [${_plantJson()}],
  "page": ${isFirstPage ? 0 : 1},
  "size": 100,
  "totalItems": 2,
  "totalPages": 2,
  "hasNext": ${isFirstPage ? 'true' : 'false'}
}
''';
    });

    final repository = DefaultAdminAccountsRepository(apiClient: apiClient);
    final result = await repository.loadPlantInventory();

    expect(result, isA<AppSuccess<List<AdminPlantListing>>>());
    expect((result as AppSuccess<List<AdminPlantListing>>).value, hasLength(2));
    expect(requestedPages, <Object?>[0, 1]);
  });

  test('loadMatchCandidates parses the match-candidate response', () async {
    final result = await _loadMatchCandidatesFromJson('''
[
  {
    "listingId": "3ce8635d-2ceb-400d-8d0a-8497b5f76e95",
    "nurseryId": "ff90c83f-3a87-415e-ad98-7b0f2b80e4b9",
    "nurseryName": "Al Barsha Verdant Nursery",
    "plantName": "Bougainvillea",
    "category": "Ornamental Shrubs",
    "specification": "Pink 3L pot, trellis trained",
    "availableQuantity": 240,
    "wholesalePriceAed": 18.50,
    "photoUrl": "/uploads/plants/bougainvillea.jpg"
  }
]
''');

    expect(result, isA<AppSuccess<List<AdminMatchCandidate>>>());
    final candidates = (result as AppSuccess<List<AdminMatchCandidate>>).value;
    expect(candidates, hasLength(1));
    expect(candidates.single.listingId, '3ce8635d-2ceb-400d-8d0a-8497b5f76e95');
    expect(candidates.single.nurseryName, 'Al Barsha Verdant Nursery');
    expect(
      candidates.single.photoUrl,
      'http://127.0.0.1:8080/uploads/plants/bougainvillea.jpg',
    );
  });
}

Future<AppResult<List<AdminPlantListing>>> _loadInventoryFromJson(
  String json,
) async {
  final apiClient = ApiClient(
    baseUrl: Uri.parse('http://127.0.0.1:8080'),
    enableNetworkLogs: false,
    getAccessToken: () => 'token',
  );
  RequestOptions? captured;
  apiClient.dio.httpClientAdapter = _JsonAdapter((options) {
    captured = options;
    return json;
  });

  final repository = DefaultAdminAccountsRepository(apiClient: apiClient);

  final result = await repository.loadPlantInventory();

  expect(captured?.uri.toString(), contains('/api/v1/admin/inventory'));
  return result;
}

Future<AppResult<List<AdminMatchCandidate>>> _loadMatchCandidatesFromJson(
  String json,
) async {
  final apiClient = ApiClient(
    baseUrl: Uri.parse('http://127.0.0.1:8080'),
    enableNetworkLogs: false,
    getAccessToken: () => 'token',
  );
  RequestOptions? captured;
  apiClient.dio.httpClientAdapter = _JsonAdapter((options) {
    captured = options;
    return json;
  });

  final repository = DefaultAdminAccountsRepository(apiClient: apiClient);

  final result = await repository.loadMatchCandidates('request-1');

  expect(
    captured?.uri.toString(),
    contains('/api/v1/admin/stock-requests/request-1/candidates'),
  );
  return result;
}

String _plantJson() {
  return '''
{
  "id": "3ce8635d-2ceb-400d-8d0a-8497b5f76e95",
  "plantName": "Bougainvillea",
  "category": "Ornamental Shrubs",
  "specification": "Pink 3L pot, trellis trained",
  "availableQuantity": 240,
  "wholesalePriceAed": 18.50,
  "photoUrl": null,
  "photoUrls": [],
  "notes": "Strong color batch for villa boundaries.",
  "createdAt": "2026-07-25T18:00:36.637167Z",
  "updatedAt": "2026-07-25T18:00:36.637167Z",
  "nursery": {
    "id": "ff90c83f-3a87-415e-ad98-7b0f2b80e4b9",
    "nurseryName": "Al Barsha Verdant Nursery",
    "contactPhone": "+971501110101",
    "addressLine": "Street 23, Al Barsha South",
    "city": "Dubai"
  }
}
''';
}

final class _JsonAdapter implements HttpClientAdapter {
  _JsonAdapter(this.responseFor);

  final String Function(RequestOptions options) responseFor;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    return ResponseBody.fromString(
      responseFor(options),
      200,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>[Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
