import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:green_warrior_app/core/result/app_result.dart';
import 'package:green_warrior_app/features/driver_jobs/domain/entities/driver_job.dart';
import 'package:green_warrior_app/features/driver_jobs/domain/repositories/driver_jobs_repository.dart';
import 'package:green_warrior_app/features/driver_jobs/presentation/state/driver_jobs_state.dart';
import 'package:green_warrior_app/features/driver_jobs/presentation/view_models/driver_jobs_dependencies.dart';
import 'package:green_warrior_app/features/driver_jobs/presentation/view_models/driver_jobs_view_model.dart';

void main() {
  test('DriverJobsViewModel loads driver jobs', () async {
    final container = ProviderContainer(
      overrides: <Override>[
        driverJobsRepositoryProvider.overrideWithValue(
          const _FakeDriverJobsRepository(),
        ),
      ],
    );
    addTearDown(container.dispose);

    await container.read(driverJobsViewModelProvider.notifier).load();

    final state = container.read(driverJobsViewModelProvider);
    expect(state.status, DriverJobsStatus.ready);
    expect(state.jobs, hasLength(1));
    expect(state.jobs.single.jobCode, 'JOB-0312');
  });
}

final class _FakeDriverJobsRepository implements DriverJobsRepository {
  const _FakeDriverJobsRepository();

  @override
  Future<AppResult<List<DriverJob>>> loadJobs() async {
    return AppSuccess<List<DriverJob>>(<DriverJob>[_job]);
  }

  @override
  Future<AppResult<DriverJob>> loadJob(String jobId) async {
    return AppSuccess<DriverJob>(_job);
  }

  @override
  Future<AppResult<DriverJob>> markPickedUp(String jobId) async {
    return AppSuccess<DriverJob>(_job);
  }

  @override
  Future<AppResult<DriverJob>> confirmDelivery({
    required String jobId,
    String? proofPhotoPath,
    String? receiverName,
    String? notes,
  }) async {
    return AppSuccess<DriverJob>(_job);
  }
}

final _job = DriverJob(
  id: 'job-1',
  stockRequestId: 'request-1',
  jobCode: 'JOB-0312',
  status: DriverJobStatus.assigned,
  plantName: 'Date palm',
  category: 'Palms',
  quantity: 4,
  pickupNurseryName: 'Green Oasis Nursery',
  pickupCity: 'Al Quoz',
  dropNurseryName: 'Al Manara Nursery',
  dropCity: 'Dubai',
  updatedAt: DateTime(2026, 7, 26),
);
