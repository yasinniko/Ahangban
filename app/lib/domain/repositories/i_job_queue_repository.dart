import '../../core/errors/app_failure.dart';
import '../entities/job.dart';

/// Persistent job queue contract.
///
/// Jobs must survive crashes/restarts. Pause/resume/cancel are first-class.
abstract class IJobQueueRepository {
  AppTask<Job> enqueue(Job job);

  AppTask<Job> getById(String jobId);

  AppTask<List<Job>> listJobs({
    JobStatus? status,
    int limit = 100,
    int offset = 0,
  });

  /// Live updates from persistence (Drift stream / background isolate).
  Stream<List<Job>> watchJobs({JobStatus? status});

  AppTask<Job> pause(String jobId);

  AppTask<Job> resume(String jobId);

  AppTask<Job> cancel(String jobId);

  AppTask<Job> updateProgress(String jobId, double progress);

  AppTask<Job> markCompleted(String jobId);

  AppTask<Job> markFailed(String jobId, String errorMessage);
}
