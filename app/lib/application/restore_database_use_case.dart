import 'package:app/core/errors/app_failure.dart';
import 'package:app/core/logging/app_logger.dart';
import 'package:app/db/app_database.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

/// Destructive live replacement is intentionally unavailable until an offline
/// restore protocol can validate, stage and atomically publish a backup.
@injectable
class RestoreDatabaseUseCase {
  RestoreDatabaseUseCase(AppDatabase db, AppLogger logger);

  AppTask<RestoreDatabaseResult> call({
    required String backupPath,
  }) => TaskEither(
    () async => const Left(
      ValidationFailure(
        'Restore is temporarily disabled. Keep your backup; offline restore requires review.',
      ),
    ),
  );
}

class RestoreDatabaseResult {
  const RestoreDatabaseResult({required this.requiresRestart});

  final bool requiresRestart;
}
