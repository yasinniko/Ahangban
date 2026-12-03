import 'package:app/core/errors/app_failure.dart';
import 'package:app/core/logging/app_logger.dart';
import 'package:app/domain/entities/corrupted_file_log.dart';
import 'package:app/domain/entities/job.dart';
import 'package:app/domain/repositories/i_integrity_repository.dart';
import 'package:app/domain/repositories/i_job_queue_repository.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';

/// Handles corrupted-file user actions (delete/ignore/repair-stub).
@injectable
class HandleCorruptedFileUseCase {
  HandleCorruptedFileUseCase(
    this._integrity,
    this._jobQueue,
    this._logger,
  ) : _uuid = const Uuid();

  HandleCorruptedFileUseCase.forTesting(
    this._integrity,
    this._jobQueue,
    this._logger, {
    Uuid? uuid,
  }) : _uuid = uuid ?? const Uuid();

  final IIntegrityRepository _integrity;
  final IJobQueueRepository _jobQueue;
  final AppLogger _logger;
  final Uuid _uuid;

  AppTask<Unit> ignore(CorruptedFileLog log) {
    return _integrity.ignoreCorruptedFile(log.id);
  }

  /// Soft-delete: enqueue quarantine job, then remove the log row.
  AppTask<Job> delete(CorruptedFileLog log) {
    return TaskEither(() async {
      final trashPath = p.join(
        p.dirname(log.filePath),
        '.musesync-trash',
        p.basename(log.filePath),
      );
      final job = Job(
        id: _uuid.v4(),
        type: JobType.fileQuarantine,
        status: JobStatus.pending,
        createdAt: DateTime.now().toUtc(),
        payload: {
          if (log.songId != null) 'songId': log.songId!,
          'sourcePath': log.filePath,
          'destinationPath': trashPath,
          'corruptedLogId': log.id,
        },
      );
      final enqueued = await _jobQueue.enqueue(job).run();
      final failure = enqueued.fold<AppFailure?>((f) => f, (_) => null);
      if (failure != null) {
        return Left(failure);
      }
      await _integrity.deleteCorruptedLog(log.id).run();
      _logger.debug('Corrupted file delete enqueued: ${log.filePath}');
      return enqueued;
    });
  }

  /// Stub — full repair lands with a deeper Rust rewriter later.
  AppTask<Unit> attemptRepair(CorruptedFileLog log) {
    return TaskEither.left(
      UnimplementedFailure(
        'Attempt Repair is not implemented yet for ${log.filePath}',
      ),
    );
  }
}
