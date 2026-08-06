import 'dart:io';

import 'package:app/core/errors/app_failure.dart';
import 'package:app/core/logging/app_logger.dart';
import 'package:app/db/app_database.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

/// Restores Drift SQLite from a backup file.
///
/// Strategy while the DB is in use:
/// 1. Truncating WAL checkpoint flushes outstanding pages to the main file.
/// 2. Close the Drift connection so OS file locks are released.
/// 3. Replace the live DB (+wal/+shm) with the backup bytes.
/// 4. Signal [requiresRestart] — callers must restart the process so a fresh
///    [AppDatabase] singleton reconnects to the restored file.
///
/// A mid-flight raw copy without checkpoint/close risks a torn snapshot;
/// we never restore by copying over an open connection.
@injectable
class RestoreDatabaseUseCase {
  RestoreDatabaseUseCase(this._db, this._logger);

  final AppDatabase _db;
  final AppLogger _logger;

  AppTask<RestoreDatabaseResult> call({required String backupPath}) {
    return TaskEither(() async {
      try {
        final source = File(backupPath);
        if (!await source.exists()) {
          return Left(
            NotFoundFailure('Backup file not found: $backupPath'),
          );
        }

        final livePath = AppDatabase.databaseFilePath;
        final liveFile = File(livePath);

        await _db.customStatement('PRAGMA wal_checkpoint(TRUNCATE)');
        await _db.close();

        // Remove WAL/SHM sidecars so the restored main DB is authoritative.
        for (final suffix in const ['-wal', '-shm']) {
          final side = File('$livePath$suffix');
          if (await side.exists()) {
            await side.delete();
          }
        }

        await liveFile.parent.create(recursive: true);
        await source.copy(livePath);

        _logger.performance('Database restored from $backupPath');
        return const Right(
          RestoreDatabaseResult(requiresRestart: true),
        );
      } catch (error) {
        if (error is AppFailure) {
          return Left(error);
        }
        return Left(
          InfrastructureFailure(
            'Database restore failed',
            cause: error,
          ),
        );
      }
    });
  }
}

class RestoreDatabaseResult {
  const RestoreDatabaseResult({required this.requiresRestart});

  final bool requiresRestart;
}
