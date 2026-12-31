import 'dart:async';

import 'package:app/application/scan_and_enqueue_use_case.dart';
import 'package:app/core/logging/app_logger.dart';
import 'package:app/data/imports/drift_import_repository.dart';
import 'package:app/data/job_queue/job_executor.dart';
import 'package:app/domain/entities/import_session.dart';
import 'package:app/domain/repositories/i_job_queue_repository.dart';
import 'package:injectable/injectable.dart';

/// One low-memory application pump; requests for multiple import sessions are
/// durable immediately, then work is scheduled without unbounded workers.
@lazySingleton
class LibraryImportCoordinator {
  LibraryImportCoordinator(
    this._repo,
    this._scanner,
    this._executor,
    this._queue,
    this._logger,
  );
  final DriftImportRepository _repo;
  final ScanAndEnqueueUseCase _scanner;
  final JobExecutor _executor;
  final IJobQueueRepository _queue;
  final AppLogger _logger;
  Future<void>? _pump;
  bool _requested = false;

  Future<ImportSession> start(String root) async {
    final session = await _repo.create(root);
    unawaited(kick());
    return session;
  }

  Future<void> pause(String id) => _repo.pause(id);
  Future<void> cancel(String id) => _repo.cancel(id);
  Future<void> resume(String id) async {
    await _repo.resume(id);
    unawaited(kick());
  }

  Future<void> kick() {
    _requested = true;
    return _pump ??= Future<void>(() async {
      try {
        while (_requested) {
          _requested = false;
          for (final session in await _repo.activeSessions()) {
            try {
              if (!session.scanComplete) await _scanner.scanSession(session.id);
              while ((await _repo.get(session.id)).active) {
                final pending =
                    (await _queue
                            .listRunnableJobs(sessionId: session.id, limit: 32)
                            .run())
                        .match((failure) => throw failure, (jobs) => jobs);
                if (pending.isEmpty) break;
                final outcome = await _executor
                    .processPending(sessionId: session.id, limit: 32)
                    .run();
                outcome.match((failure) => throw failure, (_) {});
              }
            } catch (error) {
              _logger.error(
                'Import session paused by processing error',
                error: error,
              );
            }
          }
        }
      } catch (error) {
        _logger.error('Import scheduling failed', error: error);
      } finally {
        _pump = null;
      }
    });
  }
}
