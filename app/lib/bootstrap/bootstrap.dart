import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import '../core/errors/app_failure.dart';
import '../core/logging/app_logger.dart';
import '../db/app_database.dart';
import '../data/job_queue/file_operation_journal.dart';
import '../src/rust/api/audio_parser.dart';

/// Phase 1 bootstrap: verify infrastructure wiring without UI features.
@injectable
class BootstrapUseCase {
  final AppLogger _logger;
  final AppDatabase _database;

  BootstrapUseCase(this._logger, this._database);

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

      final journal = FileOperationJournal(_database);
      await journal.completeDatabaseCommitted();
      final interrupted = await journal.interrupted();
      if (interrupted.isNotEmpty) {
        _logger.error(
          'File operations require recovery: ${interrupted.join(', ')}',
        );
      }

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
