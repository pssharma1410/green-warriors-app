import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:green_warrior_app/core/network/api_client.dart';
import 'package:green_warrior_app/core/result/app_result.dart';
import 'package:green_warrior_app/features/stock_exchange/data/repositories/default_stock_exchange_repository.dart';
import 'package:green_warrior_app/features/stock_exchange/domain/entities/nursery_dashboard.dart';
import 'package:green_warrior_app/features/stock_exchange/domain/entities/plant_category.dart';
import 'package:green_warrior_app/features/stock_exchange/domain/entities/plant_request_suggestion.dart';
import 'package:green_warrior_app/features/stock_exchange/domain/entities/stock_request.dart';

void main() {
  test('loadDashboard uses one nursery overview response', () async {
    final apiClient = ApiClient(
      baseUrl: Uri.parse('http://127.0.0.1:8080'),
      enableNetworkLogs: false,
      getAccessToken: () => 'token',
    );
    var calls = 0;
    apiClient.dio.httpClientAdapter = _JsonAdapter((options) {
      calls += 1;
      expect(options.uri.toString(), contains('/api/v1/nursery/dashboard'));
      return '''
{
  "nurseryName": "Al Manara Nursery",
  "openRequestCount": 3,
  "inTransitRequestCount": 1,
  "recentActivity": [
    {
      "id": "request-1",
      "plantName": "Date palm",
      "category": "Palms",
      "specification": "Phoenix dactylifera",
      "status": "DISPATCHED"
    }
  ]
}
''';
    });

    final result = await DefaultStockExchangeRepository(
      apiClient: apiClient,
    ).loadDashboard();

    expect(result, isA<AppSuccess<NurseryDashboard>>());
    final dashboard = (result as AppSuccess<NurseryDashboard>).value;
    expect(calls, 1);
    expect(dashboard.nurseryName, 'Al Manara Nursery');
    expect(dashboard.openRequestCount, 3);
    expect(dashboard.inTransitRequestCount, 1);
    expect(
      dashboard.recentActivity.single.status,
      StockRequestStatus.dispatched,
    );
  });

  test(
    'loadStockRequestSuggestions sends typed query and maps response',
    () async {
      final apiClient = ApiClient(
        baseUrl: Uri.parse('http://127.0.0.1:8080'),
        enableNetworkLogs: false,
        getAccessToken: () => 'token',
      );
      apiClient.dio.httpClientAdapter = _JsonAdapter((options) {
        expect(options.uri.path, '/api/v1/nursery/stock-request-suggestions');
        expect(options.uri.queryParameters['q'], 'date');
        expect(options.uri.queryParameters['category'], 'SPECIMEN_PALM');
        expect(options.uri.queryParameters['limit'], '10');
        return '''
[
  {
    "plantName": "Date palm",
    "category": "Specimen Palm",
    "specification": "60cm pot",
    "availableQuantity": 120,
    "inventoryCount": 4,
    "myPreviousRequestCount": 3,
    "globalRequestCount": 18,
    "source": "INVENTORY_AND_HISTORY"
  }
]
''';
      });

      final result = await DefaultStockExchangeRepository(apiClient: apiClient)
          .loadStockRequestSuggestions(
            query: ' date ',
            category: PlantCategory.specimenPalm,
          );

      expect(result, isA<AppSuccess<List<PlantRequestSuggestion>>>());
      final suggestions =
          (result as AppSuccess<List<PlantRequestSuggestion>>).value;
      expect(suggestions.single.plantName, 'Date palm');
      expect(suggestions.single.category, PlantCategory.specimenPalm);
      expect(suggestions.single.availableQuantity, 120);
      expect(
        suggestions.single.source,
        PlantRequestSuggestionSource.inventoryAndHistory,
      );
    },
  );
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
