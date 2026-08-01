import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:green_warrior_app/features/driver_jobs/domain/repositories/driver_jobs_repository.dart';

final driverJobsRepositoryProvider = Provider<DriverJobsRepository>((ref) {
  throw StateError('DriverJobsRepository must be overridden by the app shell.');
});
