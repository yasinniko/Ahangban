import 'package:app/core/errors/app_failure.dart';
import 'package:app/domain/entities/job.dart';
import 'package:app/domain/repositories/i_job_queue_repository.dart';
import 'package:injectable/injectable.dart';
import 'package:uuid/uuid.dart';

/// Enqueues background integrity / duplicate jobs (never runs Rust on UI).
@injectable
class EnqueueIntegrityJobsUseCase {
  EnqueueIntegrityJobsUseCase(this._jobQueue) : _uuid = const Uuid();

  EnqueueIntegrityJobsUseCase.forTesting(this._jobQueue, {Uuid? uuid})
      : _uuid = uuid ?? const Uuid();

  final IJobQueueRepository _jobQueue;
  final Uuid _uuid;

  AppTask<Job> enqueueIntegrityScan({
    required String songId,
    required String filePath,
  }) {
    final job = Job(
      id: _uuid.v4(),
      type: JobType.audioIntegrityScan,
      status: JobStatus.pending,
      createdAt: DateTime.now().toUtc(),
      payload: {
        'songId': songId,
        'filePath': filePath,
      },
    );
    return _jobQueue.enqueue(job);
  }

  AppTask<Job> enqueueDuplicateDetection({int songLimit = 2000}) {
    final job = Job(
      id: _uuid.v4(),
      type: JobType.duplicateDetection,
      status: JobStatus.pending,
      createdAt: DateTime.now().toUtc(),
      payload: {'songLimit': '$songLimit'},
    );
    return _jobQueue.enqueue(job);
  }
}
