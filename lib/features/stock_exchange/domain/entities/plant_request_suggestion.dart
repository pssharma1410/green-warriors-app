import 'package:green_warrior_app/features/stock_exchange/domain/entities/plant_category.dart';

class PlantRequestSuggestion {
  const PlantRequestSuggestion({
    required this.plantName,
    required this.category,
    required this.availableQuantity,
    required this.inventoryCount,
    required this.myPreviousRequestCount,
    required this.globalRequestCount,
    required this.source,
    this.specification,
  });

  final String plantName;
  final PlantCategory category;
  final String? specification;
  final int availableQuantity;
  final int inventoryCount;
  final int myPreviousRequestCount;
  final int globalRequestCount;
  final PlantRequestSuggestionSource source;
}

enum PlantRequestSuggestionSource {
  inventoryAndHistory,
  inventory,
  yourHistory,
  globalHistory,
  unknown;

  static PlantRequestSuggestionSource parse(String? value) {
    final normalized = value
        ?.trim()
        .replaceAll('-', '_')
        .replaceAll(' ', '_')
        .toUpperCase();
    return switch (normalized) {
      'INVENTORY_AND_HISTORY' => inventoryAndHistory,
      'INVENTORY' => inventory,
      'YOUR_HISTORY' => yourHistory,
      'GLOBAL_HISTORY' => globalHistory,
      _ => unknown,
    };
  }

  String get label {
    return switch (this) {
      PlantRequestSuggestionSource.inventoryAndHistory =>
        'Available · ordered before',
      PlantRequestSuggestionSource.inventory => 'Available in network',
      PlantRequestSuggestionSource.yourHistory => 'Ordered before',
      PlantRequestSuggestionSource.globalHistory => 'Popular request',
      PlantRequestSuggestionSource.unknown => 'Suggestion',
    };
  }
}
