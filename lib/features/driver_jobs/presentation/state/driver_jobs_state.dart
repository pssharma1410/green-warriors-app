import 'package:green_warrior_app/features/driver_jobs/domain/entities/driver_job.dart';

enum DriverJobsStatus { initial, loading, ready, submitting, failure }

enum DriverJobsFilter { all, pickups, deliveries, done }

class DriverJobsState {
  const DriverJobsState({
    this.status = DriverJobsStatus.initial,
    this.filter = DriverJobsFilter.all,
    this.jobs = const <DriverJob>[],
    this.selectedJob,
    this.errorMessage,
  });

  final DriverJobsStatus status;
  final DriverJobsFilter filter;
  final List<DriverJob> jobs;
  final DriverJob? selectedJob;
  final String? errorMessage;

  bool get isBusy =>
      status == DriverJobsStatus.loading ||
      status == DriverJobsStatus.submitting;

  List<DriverJob> get visibleJobs {
    return switch (filter) {
      DriverJobsFilter.all => jobs,
      DriverJobsFilter.pickups =>
        jobs.where((job) => job.status == DriverJobStatus.assigned).toList(),
      DriverJobsFilter.deliveries =>
        jobs
            .where(
              (job) =>
                  job.status == DriverJobStatus.pickedUp ||
                  job.status == DriverJobStatus.inTransit,
            )
            .toList(),
      DriverJobsFilter.done => jobs.where((job) => job.isDone).toList(),
    };
  }

  DriverJobsState copyWith({
    DriverJobsStatus? status,
    DriverJobsFilter? filter,
    List<DriverJob>? jobs,
    DriverJob? selectedJob,
    bool clearSelectedJob = false,
    String? errorMessage,
  }) {
    return DriverJobsState(
      status: status ?? this.status,
      filter: filter ?? this.filter,
      jobs: jobs ?? this.jobs,
      selectedJob: clearSelectedJob ? null : selectedJob ?? this.selectedJob,
      errorMessage: errorMessage,
    );
  }
}
