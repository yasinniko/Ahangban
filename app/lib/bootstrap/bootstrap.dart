import 'package:drift/drift.dart' show DoNothing;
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

  final bool Function() _holdsProcessLock;
  final String Function({required String path}) _probe;

  BootstrapUseCase(this._logger, this._database, this._queue)
    : _holdsProcessLock = (() => AppDatabase.holdsProcessLock),
      _probe = parseAudioProbe;

  /// Tests run real persistence/recovery on isolated SQLite files without
  /// taking the live application's process lock or loading its native library.
  BootstrapUseCase.forTesting(
    this._logger,
    this._database,
    this._queue, {
    required this._holdsProcessLock,
    required this._probe,
  });

  Future<AppResult<Unit>> call() async {
    final stopwatch = Stopwatch()..start();

    try {
      // Only main's exclusive process startup may touch persistence or recover
      // claims. The same guard also covers this metadata initialization.
      if (!_holdsProcessLock()) {
        throw const InfrastructureFailure(
          'Exclusive database startup lock not held',
        );
      }

      // AppMetas.id is the primary key, but key is the logical unique key.
      // Leave an existing phase row (including its value and ID) untouched.
      await _database
          .into(_database.appMetas)
          .insert(
            AppMetasCompanion.insert(key: 'phase', value: '1'),
            onConflict: DoNothing(target: [_database.appMetas.key]),
          );
      _logger.debug('Drift background isolate connection verified');

      (await _queue.recoverInterruptedJobs().run()).match(
        (f) => throw f,
        (_) {},
      );

      // Verify flutter_rust_bridge Day-1 API is reachable.
      final probe = _probe(path: 'phase1-probe');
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
