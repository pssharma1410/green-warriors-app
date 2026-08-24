import 'package:green_warrior_app/features/stock_exchange/domain/entities/plant_category.dart';
import 'package:green_warrior_app/features/stock_exchange/domain/entities/plant_request_suggestion.dart';

class PlantRequestSuggestionDto {
  const PlantRequestSuggestionDto({
    required this.plantName,
    required this.category,
    required this.availableQuantity,
    required this.inventoryCount,
    required this.myPreviousRequestCount,
    required this.globalRequestCount,
    required this.source,
    this.specification,
  });

  factory PlantRequestSuggestionDto.fromJson(Map<String, Object?> json) {
    return PlantRequestSuggestionDto(
      plantName: json['plantName'] as String,
      category: json['category'] as String,
      specification: json['specification'] as String?,
      availableQuantity: (json['availableQuantity'] as num?)?.toInt() ?? 0,
      inventoryCount: (json['inventoryCount'] as num?)?.toInt() ?? 0,
      myPreviousRequestCount:
          (json['myPreviousRequestCount'] as num?)?.toInt() ?? 0,
      globalRequestCount: (json['globalRequestCount'] as num?)?.toInt() ?? 0,
      source: json['source'] as String?,
    );
  }

  final String plantName;
  final String category;
  final String? specification;
  final int availableQuantity;
  final int inventoryCount;
  final int myPreviousRequestCount;
  final int globalRequestCount;
  final String? source;

  PlantRequestSuggestion toDomain() {
    return PlantRequestSuggestion(
      plantName: plantName,
      category: PlantCategory.parse(category),
      specification: specification,
      availableQuantity: availableQuantity,
      inventoryCount: inventoryCount,
      myPreviousRequestCount: myPreviousRequestCount,
      globalRequestCount: globalRequestCount,
      source: PlantRequestSuggestionSource.parse(source),
    );
  }
}
