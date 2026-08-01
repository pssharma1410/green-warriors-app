enum DriverJobStatus {
  assigned,
  pickedUp,
  inTransit,
  delivered,
  completed,
  unknown;

  static DriverJobStatus parse(String value) {
    return switch (value) {
      'ASSIGNED' => DriverJobStatus.assigned,
      'PICKED_UP' => DriverJobStatus.pickedUp,
      'IN_TRANSIT' => DriverJobStatus.inTransit,
      'DELIVERED' => DriverJobStatus.delivered,
      'COMPLETED' => DriverJobStatus.completed,
      _ => DriverJobStatus.unknown,
    };
  }
}

class DriverJob {
  const DriverJob({
    required this.id,
    required this.stockRequestId,
    required this.jobCode,
    required this.status,
    required this.plantName,
    required this.category,
    required this.quantity,
    required this.pickupNurseryName,
    required this.pickupCity,
    required this.dropNurseryName,
    required this.dropCity,
    required this.updatedAt,
    this.specification,
    this.pickupAddressLine,
    this.dropAddressLine,
    this.proofPhotoUrl,
    this.receiverName,
    this.notes,
    this.pickedUpAt,
    this.deliveredAt,
  });

  final String id;
  final String stockRequestId;
  final String jobCode;
  final DriverJobStatus status;
  final String plantName;
  final String category;
  final String? specification;
  final int quantity;
  final String pickupNurseryName;
  final String pickupCity;
  final String? pickupAddressLine;
  final String dropNurseryName;
  final String dropCity;
  final String? dropAddressLine;
  final String? proofPhotoUrl;
  final String? receiverName;
  final String? notes;
  final DateTime? pickedUpAt;
  final DateTime? deliveredAt;
  final DateTime updatedAt;

  bool get isDone =>
      status == DriverJobStatus.delivered ||
      status == DriverJobStatus.completed;

  bool get needsPickup => status == DriverJobStatus.assigned;

  bool get needsDelivery =>
      status == DriverJobStatus.pickedUp || status == DriverJobStatus.inTransit;
}
