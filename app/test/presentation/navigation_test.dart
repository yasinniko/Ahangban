import 'package:app/core/logging/app_logger.dart';
import 'package:app/data/integrity/drift_integrity_repository.dart';
import 'package:app/data/job_queue/drift_job_queue_repository.dart';
import 'package:app/data/job_queue/job_executor.dart';
import 'package:app/data/library/drift_music_library_repository.dart';
import 'package:app/data/network/api_rate_limiter.dart';
import 'package:app/data/settings/drift_settings_repository.dart';
import 'package:app/data/settings/job_concurrency_controller.dart';
import 'package:app/db/app_database.dart';
import 'package:app/domain/entities/app_settings.dart';
import 'package:app/presentation/features/history/history_logs_page.dart';
import 'package:app/presentation/features/home/home_dashboard_page.dart';
import 'package:app/presentation/features/integrity/integrity_hub_page.dart';
import 'package:app/presentation/features/jobs/job_queue_page.dart';
import 'package:app/presentation/features/library/library_page.dart';
import 'package:app/presentation/features/settings/settings_page.dart';
import 'package:app/presentation/providers/app_providers.dart';
import 'package:app/presentation/providers/integrity_providers.dart';
import 'package:app/presentation/providers/settings_providers.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _SilentLogger extends AppLoggerBase {
  @override
  void debug(String message, {Object? error, StackTrace? stackTrace}) {}
  @override
  void error(String message, {Object? error, StackTrace? stackTrace}) {}
  @override
  void performance(String message, {Duration? duration, Object? error}) {}
}

void main() {
  group('Navigation & Route Target Tests', () {
    late AppDatabase db;
    late _SilentLogger logger;
    late DriftSettingsRepository settingsRepo;
    late DriftMusicLibraryRepository musicLibraryRepo;
    late DriftJobQueueRepository jobQueueRepo;
    late DriftIntegrityRepository integrityRepo;
    late JobExecutor jobExecutor;

    setUp(() async {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      logger = _SilentLogger();

      settingsRepo = DriftSettingsRepository(db, logger);
      musicLibraryRepo = DriftMusicLibraryRepository(db, logger);
      jobQueueRepo = DriftJobQueueRepository(db, logger);
      integrityRepo = DriftIntegrityRepository(db, logger);
      jobExecutor = JobExecutor.forTesting(
        jobQueueRepo,
        logger,
        ({required path}) async => 'ok',
        library: musicLibraryRepo,
      );

      await settingsRepo
          .save(const AppSettings(libraryPath: '/music/sample'))
          .run();
    });

    tearDown(() async {
      await db.close();
    });

    testWidgets(
      'Primary route target pages render non-empty UI without crashing',
      (tester) async {
        final container = ProviderContainer(
          overrides: [
            settingsRepositoryProvider.overrideWithValue(settingsRepo),
            musicLibraryRepositoryProvider.overrideWithValue(musicLibraryRepo),
            jobQueueRepositoryProvider.overrideWithValue(jobQueueRepo),
            integrityRepositoryProvider.overrideWithValue(integrityRepo),
            jobExecutorProvider.overrideWithValue(jobExecutor),
            jobConcurrencyControllerProvider.overrideWithValue(
              JobConcurrencyController(),
            ),
            apiRateLimiterProvider.overrideWithValue(ApiRateLimiter()),
          ],
        );

        // 1. Home Dashboard
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const MaterialApp(home: Scaffold(body: HomeDashboardPage())),
          ),
        );
        await tester.pump();
        expect(find.text('Dashboard'), findsOneWidget);

        // 2. Jobs Queue
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const MaterialApp(home: Scaffold(body: JobQueuePage())),
          ),
        );
        await tester.pump();
        expect(find.textContaining('No jobs yet'), findsOneWidget);

        // 3. Library Page (verifies initial path populated from settings)
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const MaterialApp(home: Scaffold(body: LibraryPage())),
          ),
        );
        await tester.pump();
        expect(find.byKey(const Key('scanPathTextField')), findsOneWidget);
        expect(find.widgetWithText(TextField, '/music/sample'), findsOneWidget);

        // 4. Integrity Hub
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const MaterialApp(home: Scaffold(body: IntegrityHubPage())),
          ),
        );
        await tester.pump();
        expect(find.textContaining('Duplicates'), findsOneWidget);

        // 5. Settings Page
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const MaterialApp(home: Scaffold(body: SettingsPage())),
          ),
        );
        await tester.pump();
        expect(find.text('Appearance'), findsOneWidget);

        // 6. History Logs
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const MaterialApp(home: Scaffold(body: HistoryLogsPage())),
          ),
        );
        await tester.pump();
        expect(find.text('History & Logs'), findsOneWidget);

        container.dispose();
        await tester.pump(Duration.zero);
      },
    );
  });
}
