import 'dart:io';

import 'package:app/core/errors/app_failure.dart';
import 'package:app/core/logging/app_logger.dart';
import 'package:app/data/scanner/local_directory_scanner.dart';
import 'package:app/domain/entities/job.dart';
import 'package:app/domain/repositories/i_job_queue_repository.dart';
import 'package:app/domain/repositories/scan_evidence_repository.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'package:uuid/uuid.dart';

/// Streams a directory tree and enqueues one [JobType.audioParse] job per file.
///
/// Memory strategy:
/// - Consume [LocalDirectoryScanner.scan] as a stream (no full path list).
/// - Enqueue immediately per file (O(1) working set), not after collecting all.
@injectable
class ScanAndEnqueueUseCase {
  ScanAndEnqueueUseCase(
    this._scanner,
    this._jobQueue,
    this._logger, [
    this._evidence,
  ]);

  final LocalDirectoryScanner _scanner;
  final IJobQueueRepository _jobQueue;
  final AppLogger _logger;
  final ScanEvidenceRepository? _evidence;
  final Uuid _uuid = const Uuid();

  /// Returns the number of parse jobs enqueued.
  AppTask<int> call(String rootPath, {bool force = false}) {
    return TaskEither.tryCatch(
      () async {
        final stopwatch = Stopwatch()..start();
        var enqueued = 0;

        await for (final file in _scanner.scan(rootPath)) {
          final evidence = _evidence;
          if (!force && evidence != null) {
            final stamp = await ScanFileStamp.read(file.path);
            final stored = await evidence.readScanEvidence(file.path).run();
            final previous = stored.match(
              (failure) => throw failure,
              (value) => value,
            );
            if (stamp != null && previous != null && stamp.matches(previous)) {
              continue;
            }
          }
          final job = Job(
            id: _uuid.v4(),
            type: JobType.audioParse,
            status: JobStatus.pending,
            createdAt: DateTime.now().toUtc(),
            payload: <String, String>{'filePath': file.path},
          );

          final result = await _jobQueue.enqueue(job).run();
          result.match((failure) => throw failure, (_) => enqueued++);
        }

        stopwatch.stop();
        _logger.performance(
          'ScanAndEnqueue finished ($enqueued jobs)',
          duration: stopwatch.elapsed,
        );
        return enqueued;
      },
      (error, _) {
        if (error is AppFailure) {
          return error;
        }
        if (error is PathAccessException || error is FileSystemException) {
          return InfrastructureFailure(
            'Permission or IO error during library scan',
            cause: error,
          );
        }
        return InfrastructureFailure('Scan and enqueue failed', cause: error);
      },
    );
  }
}
