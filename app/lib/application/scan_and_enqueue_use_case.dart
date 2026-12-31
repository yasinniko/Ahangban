import 'package:app/core/errors/app_failure.dart';
import 'package:app/core/logging/app_logger.dart';
import 'package:app/data/imports/drift_import_repository.dart';
import 'package:app/data/scanner/local_directory_scanner.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

/// Durable streaming scan. Resume restarts enumeration, not a RAM cursor;
/// the journal makes already encountered paths/counters idempotent.
@injectable
class ScanAndEnqueueUseCase {
  ScanAndEnqueueUseCase(this._scanner, this._imports, this._logger);
  final LocalDirectoryScanner _scanner;
  final DriftImportRepository _imports;
  final AppLogger _logger;

  AppTask<int> call(String rootPath) => TaskEither.tryCatch(
    () async {
      final session = await _imports.create(rootPath);
      await scanSession(session.id);
      return (await _imports.get(session.id)).queued;
    },
    (error, _) => error is AppFailure
        ? error
        : InfrastructureFailure('Scan and enqueue failed', cause: error),
  );

  Future<void> scanSession(String id) async {
    final token = await _imports.claimScan(id);
    if (token == null) return;
    final stopwatch = Stopwatch()..start();
    try {
      final session = await _imports.get(id);
      await for (final entry in _scanner.discover(session.rootPath)) {
        if (!await _imports.record(id, token, entry)) return;
      }
      await _imports.finishScan(id, token);
    } catch (_) {
      await _imports.failScan(id, token);
      rethrow;
    } finally {
      await _imports.releaseScan(id, token);
      _logger.performance(
        'Import discovery yielded',
        duration: stopwatch.elapsed,
      );
    }
  }
}
