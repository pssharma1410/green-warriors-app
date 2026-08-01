import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:green_warrior_app/core/result/app_result.dart';
import 'package:green_warrior_app/features/driver_jobs/domain/entities/driver_job.dart';
import 'package:green_warrior_app/features/driver_jobs/presentation/state/driver_jobs_state.dart';
import 'package:green_warrior_app/features/driver_jobs/presentation/view_models/driver_jobs_dependencies.dart';

final driverJobsViewModelProvider =
    NotifierProvider<DriverJobsViewModel, DriverJobsState>(
      DriverJobsViewModel.new,
    );

class DriverJobsViewModel extends Notifier<DriverJobsState> {
  @override
  DriverJobsState build() => const DriverJobsState();

  Future<void> load() async {
    state = state.copyWith(status: DriverJobsStatus.loading);
    final result = await ref.read(driverJobsRepositoryProvider).loadJobs();
    state = result.when(
      success: (jobs) => state.copyWith(
        status: DriverJobsStatus.ready,
        jobs: jobs,
        selectedJob: _selectedFrom(jobs),
      ),
      failure: (failure) => state.copyWith(
        status: DriverJobsStatus.failure,
        errorMessage: failure.message,
      ),
    );
  }

  void setFilter(DriverJobsFilter filter) {
    state = state.copyWith(filter: filter);
  }

  Future<void> selectJob(String jobId) async {
    state = state.copyWith(selectedJob: _findJob(state.jobs, jobId));
    final result = await ref.read(driverJobsRepositoryProvider).loadJob(jobId);
    if (result is AppSuccess<DriverJob>) {
      state = state.copyWith(selectedJob: result.value);
    } else if (result is AppFailureResult<DriverJob>) {
      state = state.copyWith(errorMessage: result.failure.message);
    }
  }

  void clearSelection() {
    state = state.copyWith(clearSelectedJob: true);
  }

  Future<bool> markPickedUp(String jobId) async {
    state = state.copyWith(status: DriverJobsStatus.submitting);
    final result = await ref
        .read(driverJobsRepositoryProvider)
        .markPickedUp(jobId);
    return _handleJobMutation(result);
  }

  Future<bool> confirmDelivery({
    required String jobId,
    String? proofPhotoPath,
    String? receiverName,
    String? notes,
  }) async {
    state = state.copyWith(status: DriverJobsStatus.submitting);
    final result = await ref
        .read(driverJobsRepositoryProvider)
        .confirmDelivery(
          jobId: jobId,
          proofPhotoPath: proofPhotoPath,
          receiverName: receiverName,
          notes: notes,
        );
    return _handleJobMutation(result);
  }

  bool _handleJobMutation(AppResult<DriverJob> result) {
    if (result is AppFailureResult<DriverJob>) {
      state = state.copyWith(
        status: DriverJobsStatus.ready,
        errorMessage: result.failure.message,
      );
      return false;
    }
    final job = (result as AppSuccess<DriverJob>).value;
    state = state.copyWith(
      status: DriverJobsStatus.ready,
      selectedJob: job,
      jobs: state.jobs.map((item) => item.id == job.id ? job : item).toList(),
    );
    return true;
  }

  DriverJob? _selectedFrom(List<DriverJob> jobs) {
    final selected = state.selectedJob;
    if (selected == null) {
      return null;
    }
    return _findJob(jobs, selected.id);
  }

  DriverJob? _findJob(List<DriverJob> jobs, String jobId) {
    for (final job in jobs) {
      if (job.id == jobId) {
        return job;
      }
    }
    return null;
  }
}
