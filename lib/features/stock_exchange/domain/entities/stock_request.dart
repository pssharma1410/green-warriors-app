import 'package:green_warrior_app/features/stock_exchange/domain/entities/plant_category.dart';

enum StockRequestStatus {
  newRequest,
  partiallyMatched,
  matched,
  awaitingCollection,
  inTransit,
  deliveredPendingConfirmation,
  dispatched,
  completed,
  issueReported,
  cancelled,
  unknown;

  static StockRequestStatus parse(String value) {
    return switch (value) {
      'NEW' => StockRequestStatus.newRequest,
      'PARTIALLY_MATCHED' => StockRequestStatus.partiallyMatched,
      'MATCHED' => StockRequestStatus.matched,
      'AWAITING_COLLECTION' => StockRequestStatus.awaitingCollection,
      'IN_TRANSIT' => StockRequestStatus.inTransit,
      'DELIVERED_PENDING_CONFIRMATION' =>
        StockRequestStatus.deliveredPendingConfirmation,
      'DISPATCHED' => StockRequestStatus.dispatched,
      'COMPLETED' => StockRequestStatus.completed,
      'ISSUE_REPORTED' => StockRequestStatus.issueReported,
      'CANCELLED' => StockRequestStatus.cancelled,
      _ => StockRequestStatus.unknown,
    };
  }
}

enum StockRequestEventType {
  submitted,
  underReview,
  stockLocated,
  awaitingCollection,
  inTransit,
  delivered,
  completed,
  issueReported,
  unknown;

  static StockRequestEventType parse(String value) {
    return switch (value) {
      'SUBMITTED' => StockRequestEventType.submitted,
      'UNDER_REVIEW' => StockRequestEventType.underReview,
      'STOCK_LOCATED' => StockRequestEventType.stockLocated,
      'AWAITING_COLLECTION' => StockRequestEventType.awaitingCollection,
      'IN_TRANSIT' => StockRequestEventType.inTransit,
      'DELIVERED' => StockRequestEventType.delivered,
      'COMPLETED' => StockRequestEventType.completed,
      'ISSUE_REPORTED' => StockRequestEventType.issueReported,
      _ => StockRequestEventType.unknown,
    };
  }
}

class StockRequestEvent {
  const StockRequestEvent({
    required this.id,
    required this.type,
    required this.title,
    required this.createdAt,
    this.description,
  });

  final String id;
  final StockRequestEventType type;
  final String title;
  final String? description;
  final DateTime createdAt;
}

class StockRequest {
  const StockRequest({
    required this.id,
    required this.plantName,
    required this.category,
    required this.quantity,
    required this.status,
    required this.matchedQuantity,
    this.events = const <StockRequestEvent>[],
    this.specification,
    this.requiredBy,
    this.deliveryNote,
    this.referencePhotoUrl,
  });

  final String id;
  final String plantName;
  final PlantCategory category;
  final String? specification;
  final int quantity;
  final DateTime? requiredBy;
  final String? deliveryNote;
  final String? referencePhotoUrl;
  final StockRequestStatus status;
  final int matchedQuantity;
  final List<StockRequestEvent> events;
}
