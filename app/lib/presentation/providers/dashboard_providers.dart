import 'package:app/core/logging/app_logger.dart';
import 'package:app/di/service_locator.dart';
import 'package:app/domain/entities/dashboard_stats.dart';
import 'package:app/domain/entities/job.dart';
import 'package:app/domain/entities/log_entry.dart';
import 'package:app/domain/repositories/i_dashboard_repository.dart';
import 'package:app/presentation/providers/app_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final dashboardRepositoryProvider = Provider<IDashboardRepository>(
  (ref) => getIt<IDashboardRepository>(),
);

final appLoggerProvider = Provider<AppLogger>(
  (ref) => getIt<AppLogger>(),
);

/// Reactive dashboard aggregates (SQL counts on Drift isolate).
final dashboardStatsProvider = StreamProvider<DashboardStats>((ref) {
  return ref.watch(dashboardRepositoryProvider).watchStats();
});

/// Buffered logger lines for History & Logs.
final logEntriesProvider = StreamProvider<List<LogEntry>>((ref) {
  return ref.watch(appLoggerProvider).watchEntries();
});

/// Recently completed / failed jobs for the history pane.
final jobHistoryProvider = Provider<AsyncValue<List<Job>>>((ref) {
  final asyncJobs = ref.watch(jobsStreamProvider);
  return asyncJobs.whenData((jobs) {
    final history = jobs
        .where(
          (j) =>
              j.status == JobStatus.completed ||
              j.status == JobStatus.failed ||
              j.status == JobStatus.cancelled,
        )
        .take(100)
        .toList(growable: false);
    return history;
  });
});
