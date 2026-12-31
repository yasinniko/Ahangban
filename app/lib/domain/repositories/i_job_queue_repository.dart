import '../../core/errors/app_failure.dart';
import '../entities/job.dart';

/// An unforgeable-per-attempt persisted claim. Workers must use this exact
/// identity for every checkpoint and terminal transition.
class JobRun {
  const JobRun(this.job, this.token);
  final Job job;
  final String token;
}

/// Persistent job queue contract. Claims and state transitions are atomic.
abstract class IJobQueueRepository {
  AppTask<Job> enqueue(Job job);
  AppTask<Job> getById(String jobId);

  AppTask<List<Job>> listJobs({
    JobStatus? status,
    int limit = 100,
    int offset = 0,
  });

  AppTask<List<Job>> listRunnableJobs({String? sessionId, int limit = 32});
  Stream<List<Job>> watchJobs({JobStatus? status});

  AppTask<Job> pause(String jobId);
  AppTask<Job> resume(String jobId);
  AppTask<Job> cancel(String jobId);

  /// Null means no claim was acquired, not successful work.
  AppTask<JobRun?> claim(String jobId);
  AppTask<bool> checkpoint(JobRun run);

  /// Executes a database-only callback in the same transaction as completion.
  /// An invalidated claim cannot publish a song or complete a cancelled job.
  AppTask<Job> complete(JobRun run, {Future<void> Function()? commit});
  AppTask<Job> fail(JobRun run, String errorMessage);
  AppTask<void> release(JobRun run);

  /// Only at exclusive application startup, before scheduling workers.
  AppTask<int> recoverInterruptedJobs();
}
