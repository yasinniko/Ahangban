import 'dart:async';

import 'package:app/core/errors/app_failure.dart';
import 'package:app/core/logging/app_logger.dart';
import 'package:app/db/app_database.dart';
import 'package:app/domain/entities/dashboard_stats.dart';
import 'package:app/domain/repositories/i_dashboard_repository.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: IDashboardRepository)
class DriftDashboardRepository implements IDashboardRepository {
  DriftDashboardRepository(this._db, this._logger);

  final AppDatabase _db;
  final AppLogger _logger;

  @override
  AppTask<DashboardStats> loadStats() {
    return TaskEither.tryCatch(
      () async => _queryStats(),
      _mapError,
    );
  }

  @override
  Stream<DashboardStats> watchStats() {
    // Re-query aggregates whenever any contributing table mutates.
    // Drift streams run on the background isolate; UI only receives ints.
    return Stream.multi((controller) {
      Future<void> emit() async {
        try {
          controller.add(await _queryStats());
        } catch (error, stack) {
          controller.addError(error, stack);
        }
      }

      emit();

      final subs = <StreamSubscription<dynamic>>[
        _db.select(_db.songRecords).watch().listen((_) => emit()),
        _db.select(_db.jobRecords).watch().listen((_) => emit()),
        _db.select(_db.corruptedFileRecords).watch().listen((_) => emit()),
        _db.select(_db.duplicateGroupRecords).watch().listen((_) => emit()),
      ];

      controller.onCancel = () async {
        for (final sub in subs) {
          await sub.cancel();
        }
      };
    });
  }

  Future<DashboardStats> _queryStats() async {
    final stopwatch = Stopwatch()..start();

    final totalSongs = await _count(
      'SELECT COUNT(*) AS c FROM song_records',
    );
    // Missing tags: empty title or no artist association.
    final missingTags = await _count(
      "SELECT COUNT(*) AS c FROM song_records "
      "WHERE title = '' OR title = 'Unknown' OR artist_id IS NULL",
    );
    final corruptedFiles = await _count(
      'SELECT COUNT(*) AS c FROM corrupted_file_records WHERE ignored = 0',
    );
    final duplicateGroups = await _count(
      'SELECT COUNT(*) AS c FROM duplicate_group_records',
    );
    final pendingJobs = await _count(
      "SELECT COUNT(*) AS c FROM job_records WHERE status = 'pending'",
    );
    final runningJobs = await _count(
      "SELECT COUNT(*) AS c FROM job_records WHERE status = 'running'",
    );
    final completedJobs = await _count(
      "SELECT COUNT(*) AS c FROM job_records WHERE status = 'completed'",
    );
    final failedJobs = await _count(
      "SELECT COUNT(*) AS c FROM job_records WHERE status = 'failed'",
    );

    stopwatch.stop();
    _logger.performance(
      'Dashboard stats queried',
      duration: stopwatch.elapsed,
    );

    return DashboardStats(
      totalSongs: totalSongs,
      missingTags: missingTags,
      corruptedFiles: corruptedFiles,
      duplicateGroups: duplicateGroups,
      pendingJobs: pendingJobs,
      runningJobs: runningJobs,
      completedJobs: completedJobs,
      failedJobs: failedJobs,
    );
  }

  Future<int> _count(String sql) async {
    final row = await _db.customSelect(sql).getSingle();
    return row.read<int>('c');
  }

  AppFailure _mapError(Object error, StackTrace stackTrace) {
    if (error is AppFailure) {
      return error;
    }
    return InfrastructureFailure(
      'Dashboard stats query failed',
      cause: error,
    );
  }
}
