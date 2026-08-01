import 'package:green_warrior_app/features/driver_jobs/domain/entities/driver_job.dart';

class DriverJobDto {
  const DriverJobDto({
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

  factory DriverJobDto.fromJson(Map<String, Object?> json) {
    return DriverJobDto(
      id: json['id'] as String,
      stockRequestId: json['stockRequestId'] as String,
      jobCode: json['jobCode'] as String,
      status: json['status'] as String,
      plantName: json['plantName'] as String,
      category: json['category'] as String,
      specification: json['specification'] as String?,
      quantity: json['quantity'] as int,
      pickupNurseryName: json['pickupNurseryName'] as String,
      pickupCity: json['pickupCity'] as String? ?? '',
      pickupAddressLine: json['pickupAddressLine'] as String?,
      dropNurseryName: json['dropNurseryName'] as String,
      dropCity: json['dropCity'] as String? ?? '',
      dropAddressLine: json['dropAddressLine'] as String?,
      proofPhotoUrl: json['proofPhotoUrl'] as String?,
      receiverName: json['receiverName'] as String?,
      notes: json['notes'] as String?,
      pickedUpAt: json['pickedUpAt'] as String?,
      deliveredAt: json['deliveredAt'] as String?,
      updatedAt: json['updatedAt'] as String,
    );
  }

  factory DriverJobDto.fromJsonWithBaseUrl(
    Map<String, Object?> json,
    Uri baseUrl,
  ) {
    final dto = DriverJobDto.fromJson(json);
    return DriverJobDto(
      id: dto.id,
      stockRequestId: dto.stockRequestId,
      jobCode: dto.jobCode,
      status: dto.status,
      plantName: dto.plantName,
      category: dto.category,
      specification: dto.specification,
      quantity: dto.quantity,
      pickupNurseryName: dto.pickupNurseryName,
      pickupCity: dto.pickupCity,
      pickupAddressLine: dto.pickupAddressLine,
      dropNurseryName: dto.dropNurseryName,
      dropCity: dto.dropCity,
      dropAddressLine: dto.dropAddressLine,
      proofPhotoUrl: _absoluteUrl(dto.proofPhotoUrl, baseUrl),
      receiverName: dto.receiverName,
      notes: dto.notes,
      pickedUpAt: dto.pickedUpAt,
      deliveredAt: dto.deliveredAt,
      updatedAt: dto.updatedAt,
    );
  }

  final String id;
  final String stockRequestId;
  final String jobCode;
  final String status;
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
  final String? pickedUpAt;
  final String? deliveredAt;
  final String updatedAt;

  DriverJob toDomain() {
    return DriverJob(
      id: id,
      stockRequestId: stockRequestId,
      jobCode: jobCode,
      status: DriverJobStatus.parse(status),
      plantName: plantName,
      category: category,
      specification: specification,
      quantity: quantity,
      pickupNurseryName: pickupNurseryName,
      pickupCity: pickupCity,
      pickupAddressLine: pickupAddressLine,
      dropNurseryName: dropNurseryName,
      dropCity: dropCity,
      dropAddressLine: dropAddressLine,
      proofPhotoUrl: proofPhotoUrl,
      receiverName: receiverName,
      notes: notes,
      pickedUpAt: pickedUpAt == null ? null : DateTime.tryParse(pickedUpAt!),
      deliveredAt: deliveredAt == null ? null : DateTime.tryParse(deliveredAt!),
      updatedAt: DateTime.tryParse(updatedAt) ?? DateTime(1970),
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
