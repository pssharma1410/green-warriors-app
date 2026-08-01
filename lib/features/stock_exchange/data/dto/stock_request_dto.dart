import 'package:green_warrior_app/features/stock_exchange/domain/entities/stock_request.dart';
import 'package:green_warrior_app/features/stock_exchange/domain/entities/plant_category.dart';

class StockRequestDto {
  const StockRequestDto({
    required this.id,
    required this.plantName,
    required this.category,
    required this.quantity,
    required this.status,
    required this.matchedQuantity,
    this.events = const <StockRequestEventDto>[],
    this.specification,
    this.requiredBy,
    this.deliveryNote,
    this.referencePhotoUrl,
  });

  factory StockRequestDto.fromJson(Map<String, Object?> json) {
    return StockRequestDto(
      id: json['id'] as String,
      plantName: json['plantName'] as String,
      category: json['category'] as String,
      specification: json['specification'] as String?,
      quantity: json['quantity'] as int,
      requiredBy: json['requiredBy'] as String?,
      deliveryNote: json['deliveryNote'] as String?,
      referencePhotoUrl: json['referencePhotoUrl'] as String?,
      status: json['status'] as String,
      matchedQuantity: json['matchedQuantity'] as int? ?? 0,
      events: (json['events'] as List<Object?>? ?? const <Object?>[])
          .whereType<Map<String, Object?>>()
          .map(StockRequestEventDto.fromJson)
          .toList(),
    );
  }

  factory StockRequestDto.fromJsonWithBaseUrl(
    Map<String, Object?> json,
    Uri baseUrl,
  ) {
    final dto = StockRequestDto.fromJson(json);
    return StockRequestDto(
      id: dto.id,
      plantName: dto.plantName,
      category: dto.category,
      specification: dto.specification,
      quantity: dto.quantity,
      requiredBy: dto.requiredBy,
      deliveryNote: dto.deliveryNote,
      referencePhotoUrl: _absoluteUrl(dto.referencePhotoUrl, baseUrl),
      status: dto.status,
      matchedQuantity: dto.matchedQuantity,
      events: dto.events,
    );
  }

  final String id;
  final String plantName;
  final String category;
  final String? specification;
  final int quantity;
  final String? requiredBy;
  final String? deliveryNote;
  final String? referencePhotoUrl;
  final String status;
  final int matchedQuantity;
  final List<StockRequestEventDto> events;

  StockRequest toDomain() {
    return StockRequest(
      id: id,
      plantName: plantName,
      category: PlantCategory.parse(category),
      specification: specification,
      quantity: quantity,
      requiredBy: requiredBy == null ? null : DateTime.tryParse(requiredBy!),
      deliveryNote: deliveryNote,
      referencePhotoUrl: referencePhotoUrl,
      status: StockRequestStatus.parse(status),
      matchedQuantity: matchedQuantity,
      events: events.map((event) => event.toDomain()).toList(),
    );
  }
}

class StockRequestEventDto {
  const StockRequestEventDto({
    required this.id,
    required this.type,
    required this.title,
    required this.createdAt,
    this.description,
  });

  factory StockRequestEventDto.fromJson(Map<String, Object?> json) {
    return StockRequestEventDto(
      id: json['id'] as String,
      type: json['type'] as String,
      title: json['title'] as String,
      description: json['description'] as String?,
      createdAt: json['createdAt'] as String,
    );
  }

  final String id;
  final String type;
  final String title;
  final String? description;
  final String createdAt;

  StockRequestEvent toDomain() {
    return StockRequestEvent(
      id: id,
      type: StockRequestEventType.parse(type),
      title: title,
      description: description,
      createdAt: DateTime.tryParse(createdAt) ?? DateTime(1970),
    );
  }
}

String? _absoluteUrl(String? value, Uri baseUrl) {
  if (value == null || value.isEmpty) {
    return null;
  }
  final uri = Uri.tryParse(value);
  if (uri != null && uri.hasScheme) {
    return value;
  }
  return baseUrl.replace(path: value).toString();
}
