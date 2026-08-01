import 'package:green_warrior_app/core/result/app_result.dart';
import 'package:green_warrior_app/features/driver_jobs/domain/entities/driver_job.dart';

abstract interface class DriverJobsRepository {
  Future<AppResult<List<DriverJob>>> loadJobs();

  Future<AppResult<DriverJob>> loadJob(String jobId);

  Future<AppResult<DriverJob>> markPickedUp(String jobId);

  Future<AppResult<DriverJob>> confirmDelivery({
    required String jobId,
    String? proofPhotoPath,
    String? receiverName,
    String? notes,
  });
}
