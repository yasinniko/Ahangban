import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import '../core/errors/app_failure.dart';
import '../core/logging/app_logger.dart';
import '../db/app_database.dart';
import '../domain/repositories/i_job_queue_repository.dart';
import '../src/rust/api/audio_parser.dart';

/// Phase 1 bootstrap: verify infrastructure wiring without UI features.
@injectable
class BootstrapUseCase {
  final AppLogger _logger;
  final AppDatabase _database;

  final IJobQueueRepository _queue;

  BootstrapUseCase(this._logger, this._database, this._queue);

  Future<AppResult<Unit>> call() async {
    final stopwatch = Stopwatch()..start();

    try {
      // Touch Drift so the background isolate connection is established.
      await _database
          .into(_database.appMetas)
          .insertOnConflictUpdate(
            AppMetasCompanion.insert(key: 'phase', value: '1'),
          );
      _logger.debug('Drift background isolate connection verified');

      // Only main's exclusive process startup is allowed to recover claims.
      if (!AppDatabase.holdsProcessLock) {
        throw const InfrastructureFailure(
          'Exclusive database startup lock not held',
        );
      }
      (await _queue.recoverInterruptedJobs().run()).match(
        (f) => throw f,
        (_) {},
      );

      // Verify flutter_rust_bridge Day-1 API is reachable.
      final probe = parseAudioProbe(path: 'phase1-probe');
      _logger.debug('Rust bridge probe: $probe');

      stopwatch.stop();
      _logger.performance('Bootstrap completed', duration: stopwatch.elapsed);
      return const Right(unit);
    } catch (error, stackTrace) {
      stopwatch.stop();
      _logger.error('Bootstrap failed', error: error, stackTrace: stackTrace);
      return Left(
        InfrastructureFailure('Phase 1 bootstrap failed', cause: error),
      );
    }
  }
}
