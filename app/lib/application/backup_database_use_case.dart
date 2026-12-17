import 'dart:io';

import 'package:app/core/errors/app_failure.dart';
import 'package:app/core/logging/app_logger.dart';
import 'package:app/db/app_database.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'package:path/path.dart' as p;

/// Creates a consistent SQLite snapshot while the live DB remains open.
///
/// Uses `VACUUM INTO`, which SQLite guarantees is a consistent copy without
/// requiring the connection to close. Prefer this over a raw file copy while
/// WAL writers may still be active.
@injectable
class BackupDatabaseUseCase {
  BackupDatabaseUseCase(this._db, this._logger);

  final AppDatabase _db;
  final AppLogger _logger;

  AppTask<String> call({required String destinationPath}) {
    return TaskEither(() async {
      try {
        final dest = destinationPath.trim();
        if (dest.isEmpty) {
          return const Left(
            ValidationFailure('Backup destination path is empty'),
          );
        }

        final destFile = File(dest);
        final absolute = p.normalize(p.absolute(dest));
        final live = p.normalize(p.absolute(AppDatabase.databaseFilePath));
        if ([
          live,
          '$live-wal',
          '$live-shm',
          '$live-journal',
        ].any((path) => p.equals(path, absolute))) {
          return const Left(
            ValidationFailure('Backup destination is a live database path'),
          );
        }
        // Never remove or overwrite existing data, including symlinks.
        if (await FileSystemEntity.type(dest, followLinks: false) !=
            FileSystemEntityType.notFound) {
          return const Left(
            ConflictFailure(
              'Backup destination already exists; choose a new path',
            ),
          );
        }
        await destFile.parent.create(recursive: true);
        // SQLite also rejects an existing nonempty destination if it appears
        // before VACUUM INTO executes.

        // Escape single quotes for the SQL literal.
        final escaped = dest.replaceAll("'", "''");
        await _db.customStatement("VACUUM INTO '$escaped'");

        _logger.performance('Database backup written to $dest');
        return Right(dest);
      } catch (error) {
        if (error is AppFailure) {
          return Left(error);
        }
        return Left(
          InfrastructureFailure('Database backup failed', cause: error),
        );
      }
    });
  }

  /// Suggests a timestamped backup filename under [directory].
  static String suggestPath(String directory) {
    final stamp = DateTime.now()
        .toUtc()
        .toIso8601String()
        .replaceAll(':', '-')
        .split('.')
        .first;
    return p.join(directory, 'ahangban-backup-$stamp.sqlite');
  }
}
