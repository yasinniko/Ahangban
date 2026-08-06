import 'package:app/application/analyze_audio_integrity_use_case.dart';
import 'package:app/application/detect_duplicates_use_case.dart';
import 'package:app/application/execute_undo_use_case.dart';
import 'package:app/core/errors/app_failure.dart';
import 'package:app/core/logging/app_logger.dart';
import 'package:app/domain/dtos/undo_payload.dart';
import 'package:app/domain/entities/job.dart';
import 'package:app/domain/entities/song.dart';
import 'package:app/domain/repositories/i_job_queue_repository.dart';
import 'package:app/domain/repositories/i_music_library_repository.dart';
import 'package:app/src/rust/api/audio_parser.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';

typedef AudioProbeFn = String Function({required String path});

/// Executes pending jobs from the persistent queue.
///
/// CPU-heavy integrity / hash work is invoked here so it never runs on the UI
/// isolate — callers enqueue jobs and process them via [processPending].
@injectable
class JobExecutor {
  JobExecutor(
    this._jobQueue,
    this._logger,
    this._library,
    this._executeUndo,
    this._analyzeIntegrity,
    this._detectDuplicates,
  ) : _audioProbe = parseAudioProbe;

  /// Test constructor that injects a fake probe (avoids native Rust).
  JobExecutor.forTesting(
    this._jobQueue,
    this._logger,
    this._audioProbe, {
    this._library,
    this._executeUndo,
    this._analyzeIntegrity,
    this._detectDuplicates,
  });

  final IJobQueueRepository _jobQueue;
  final AppLogger _logger;
  final IMusicLibraryRepository? _library;
  final ExecuteUndoUseCase? _executeUndo;
  final AnalyzeAudioIntegrityUseCase? _analyzeIntegrity;
  final DetectDuplicatesUseCase? _detectDuplicates;
  final AudioProbeFn _audioProbe;
  final Uuid _uuid = const Uuid();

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

        switch (job.type) {
          case JobType.audioParse:
            await _executeAudioParse(job);
          case JobType.undo:
            await _executeUndoJob(job);
          case JobType.audioIntegrityScan:
            await _executeIntegrityScan(job);
          case JobType.duplicateDetection:
            await _executeDuplicateDetection(job);
          default:
            throw UnimplementedFailure(
              'Job type ${job.type.name} is not executable yet',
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

  Future<void> _executeIntegrityScan(Job job) async {
    final analyze = _analyzeIntegrity;
    if (analyze == null) {
      throw const UnimplementedFailure(
        'AnalyzeAudioIntegrityUseCase is not wired',
      );
    }
    final filePath = job.payload['filePath'];
    final songId = job.payload['songId'];
    if (filePath == null ||
        filePath.isEmpty ||
        songId == null ||
        songId.isEmpty) {
      throw const ValidationFailure(
        'audioIntegrityScan requires payload.songId and payload.filePath',
      );
    }

    final result = await analyze(songId: songId, filePath: filePath).run();
    result.match(
      (failure) => throw failure,
      (_) {},
    );

    final progress = await _jobQueue.updateProgress(job.id, 0.9).run();
    progress.match(
      (failure) => throw failure,
      (_) {},
    );
  }

  Future<void> _executeDuplicateDetection(Job job) async {
    final detect = _detectDuplicates;
    if (detect == null) {
      throw const UnimplementedFailure('DetectDuplicatesUseCase is not wired');
    }
    final limit = int.tryParse(job.payload['songLimit'] ?? '') ?? 2000;
    final result = await detect(songLimit: limit).run();
    result.match(
      (failure) => throw failure,
      (_) {},
    );
    final progress = await _jobQueue.updateProgress(job.id, 0.9).run();
    progress.match(
      (failure) => throw failure,
      (_) {},
    );
  }

  Future<void> _executeUndoJob(Job job) async {
    final executeUndo = _executeUndo;
    if (executeUndo == null) {
      throw const UnimplementedFailure('ExecuteUndoUseCase is not wired');
    }
    final payload = UndoPayload.tryFromJobPayload(job.payload);
    if (payload == null) {
      throw const ValidationFailure('undo job missing valid UndoPayload');
    }

    final stopwatch = Stopwatch()..start();
    final result = await executeUndo(payload).run();
    stopwatch.stop();
    result.match(
      (failure) => throw failure,
      (_) {},
    );

    _logger.performance(
      'Undo ${payload.operation.name} for ${payload.songId}',
      duration: stopwatch.elapsed,
    );

    final progress = await _jobQueue.updateProgress(job.id, 0.9).run();
    progress.match(
      (failure) => throw failure,
      (_) {},
    );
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

    final library = _library;
    if (library != null) {
      final existing = await library.findSongByFilePath(filePath).run();
      final existingSong = existing.match(
        (failure) => throw failure,
        (song) => song,
      );

      final song = Song(
        id: existingSong?.id ?? _uuid.v4(),
        filePath: filePath,
        title: existingSong?.title ?? p.basenameWithoutExtension(filePath),
        lastScannedAt: DateTime.now().toUtc(),
      );
      final upserted = await library.upsertSong(song).run();
      upserted.match(
        (failure) => throw failure,
        (_) {},
      );
    }

    final progress = await _jobQueue.updateProgress(job.id, 0.9).run();
    progress.match(
      (failure) => throw failure,
      (_) {},
    );
  }
}
