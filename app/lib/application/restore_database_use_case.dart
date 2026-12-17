import 'dart:io';

import 'package:app/core/errors/app_failure.dart';
import 'package:app/core/logging/app_logger.dart';
import 'package:app/db/app_database.dart';
import 'package:app/db/database_restore.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

/// Stages a validated snapshot. Startup applies it before opening Drift or
/// starting any job workers.
@injectable
class RestoreDatabaseUseCase {
  RestoreDatabaseUseCase(this._db, this._logger);

  final AppDatabase _db;
  final AppLogger _logger;

  AppTask<RestoreDatabaseResult> call({required String backupPath}) {
    return TaskEither(() async {
      try {
        if (!await File(backupPath).exists()) {
          return Left(NotFoundFailure('Backup file not found: $backupPath'));
        }
        await DatabaseRestore.stage(
          backupPath,
          AppDatabase.databaseFilePath,
          _db.schemaVersion,
        );
        _logger.performance('Database restore staged from $backupPath');
        return const Right(RestoreDatabaseResult(requiresRestart: true));
      } on FormatException catch (error) {
        return Left(ValidationFailure(error.message, cause: error));
      } catch (error) {
        return Left(
          InfrastructureFailure(
            'Could not stage database restore',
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
