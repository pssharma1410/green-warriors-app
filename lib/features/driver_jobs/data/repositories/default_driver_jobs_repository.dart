import 'package:dio/dio.dart';
import 'package:green_warrior_app/core/errors/app_failure.dart';
import 'package:green_warrior_app/core/network/api_client.dart';
import 'package:green_warrior_app/core/network/network_failure_mapper.dart';
import 'package:green_warrior_app/core/result/app_result.dart';
import 'package:green_warrior_app/features/driver_jobs/data/dto/driver_job_dto.dart';
import 'package:green_warrior_app/features/driver_jobs/domain/entities/driver_job.dart';
import 'package:green_warrior_app/features/driver_jobs/domain/repositories/driver_jobs_repository.dart';

final class DefaultDriverJobsRepository implements DriverJobsRepository {
  const DefaultDriverJobsRepository({required ApiClient apiClient})
    : _apiClient = apiClient;

  final ApiClient _apiClient;

  @override
  Future<AppResult<List<DriverJob>>> loadJobs() async {
    try {
      final response = await _apiClient.dio.get<List<Object?>>(
        '/api/v1/driver/jobs',
      );
      return AppSuccess<List<DriverJob>>(
        response.data!
            .whereType<Map<String, Object?>>()
            .map(
              (json) => DriverJobDto.fromJsonWithBaseUrl(
                json,
                Uri.parse(_apiClient.dio.options.baseUrl),
              ),
            )
            .map((dto) => dto.toDomain())
            .toList(),
      );
    } on DioException catch (exception) {
      return AppFailureResult<List<DriverJob>>(_mapFailure(exception));
    }
  }

  @override
  Future<AppResult<DriverJob>> loadJob(String jobId) {
    return _jobRequest(
      () => _apiClient.dio.get<Map<String, Object?>>(
        '/api/v1/driver/jobs/$jobId',
      ),
    );
  }

  @override
  Future<AppResult<DriverJob>> markPickedUp(String jobId) {
    return _jobRequest(
      () => _apiClient.dio.post<Map<String, Object?>>(
        '/api/v1/driver/jobs/$jobId/mark-picked-up',
      ),
    );
  }

  @override
  Future<AppResult<DriverJob>> confirmDelivery({
    required String jobId,
    String? proofPhotoPath,
    String? receiverName,
    String? notes,
  }) async {
    try {
      final response = await _apiClient.dio.post<Map<String, Object?>>(
        '/api/v1/driver/jobs/$jobId/confirm-delivery',
        data: await _formData(<String, Object?>{
          'receiverName': receiverName,
          'notes': notes,
        }, proofPhotoPath: proofPhotoPath),
      );
      return AppSuccess<DriverJob>(
        DriverJobDto.fromJsonWithBaseUrl(
          response.data!,
          Uri.parse(_apiClient.dio.options.baseUrl),
        ).toDomain(),
      );
    } on DioException catch (exception) {
      return AppFailureResult<DriverJob>(_mapFailure(exception));
    }
  }

  Future<AppResult<DriverJob>> _jobRequest(
    Future<Response<Map<String, Object?>>> Function() request,
  ) async {
    try {
      final response = await request();
      return AppSuccess<DriverJob>(
        DriverJobDto.fromJsonWithBaseUrl(
          response.data!,
          Uri.parse(_apiClient.dio.options.baseUrl),
        ).toDomain(),
      );
    } on DioException catch (exception) {
      return AppFailureResult<DriverJob>(_mapFailure(exception));
    }
  }

  Future<FormData> _formData(
    Map<String, Object?> fields, {
    String? proofPhotoPath,
  }) async {
    final map = <String, Object?>{
      for (final entry in fields.entries)
        if (entry.value != null) entry.key: entry.value,
    };
    if (proofPhotoPath != null) {
      map['proofPhoto'] = await MultipartFile.fromFile(proofPhotoPath);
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
