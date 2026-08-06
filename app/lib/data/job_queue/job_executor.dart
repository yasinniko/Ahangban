import 'package:app/core/errors/app_failure.dart';
import 'package:app/core/logging/app_logger.dart';
import 'package:app/domain/entities/job.dart';
import 'package:app/domain/repositories/i_job_queue_repository.dart';
import 'package:app/src/rust/api/audio_parser.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

typedef AudioProbeFn = String Function({required String path});

/// Executes pending jobs from the persistent queue.
///
/// For [JobType.audioParse], invokes the Day-1 Rust `parseAudioProbe` bridge.
@injectable
class JobExecutor {
  JobExecutor(this._jobQueue, this._logger) : _audioProbe = parseAudioProbe;

  /// Test constructor that injects a fake probe (avoids native Rust).
  JobExecutor.forTesting(
    this._jobQueue,
    this._logger,
    this._audioProbe,
  );

  final IJobQueueRepository _jobQueue;
  final AppLogger _logger;
  final AudioProbeFn _audioProbe;

  /// Processes up to [limit] pending jobs in creation order.
  AppTask<int> processPending({int limit = 32}) {
    return TaskEither(() async {
      try {
        final pendingResult = await _jobQueue
            .listJobs(status: JobStatus.pending, limit: limit)
            .run();

        final pending = pendingResult.match(
          (failure) => throw failure,
          (jobs) => jobs,
        );

        var processed = 0;
        for (final job in pending) {
          final outcome = await execute(job).run();
          outcome.match(
            (failure) {
              _logger.error(
                'Job execution failed: ${job.id}',
                error: failure,
              );
            },
            (_) => processed++,
          );
        }
        return Right(processed);
      } catch (error) {
        if (error is AppFailure) {
          return Left(error);
        }
        return Left(
          InfrastructureFailure(
            'Failed while processing pending jobs',
            cause: error,
          ),
        );
      }
    });
  }

  /// Executes a single job (checks status transitions carefully).
  AppTask<Job> execute(Job job) {
    return TaskEither(() async {
      try {
        if (job.status == JobStatus.cancelled ||
            job.status == JobStatus.completed) {
          return Right(job);
        }
        if (job.status == JobStatus.paused) {
          throw JobFailure('Paused job cannot execute', jobId: job.id);
        }

        final runningResult =
            await _jobQueue.updateProgress(job.id, 0.01).run();
        runningResult.match(
          (failure) => throw failure,
          (_) {},
        );

        if (job.type == JobType.audioParse) {
          await _executeAudioParse(job);
        } else {
          throw UnimplementedFailure(
            'Job type ${job.type.name} is not executable in Phase 3',
          );
        }

        final completed = await _jobQueue.markCompleted(job.id).run();
        return completed.match(
          Left.new,
          Right.new,
        );
      } catch (error) {
        final failure = error is AppFailure
            ? error
            : InfrastructureFailure('Job execution failed', cause: error);
        await _jobQueue.markFailed(job.id, failure.message).run();
        return Left(failure);
      }
    });
  }

  Future<void> _executeAudioParse(Job job) async {
    final filePath = job.payload['filePath'];
    if (filePath == null || filePath.isEmpty) {
      throw const ValidationFailure(
        'audioParse job missing payload.filePath',
      );
    }

    final stopwatch = Stopwatch()..start();
    final probe = _audioProbe(path: filePath);
    stopwatch.stop();

    _logger.performance(
      'Rust parseAudioProbe for $filePath -> $probe',
      duration: stopwatch.elapsed,
    );

    final progress = await _jobQueue.updateProgress(job.id, 0.9).run();
    progress.match(
      (failure) => throw failure,
      (_) {},
    );
  }
}
