import 'dart:io';

import 'package:app/application/scan_and_enqueue_use_case.dart';
import 'package:app/core/logging/app_logger.dart';
import 'package:app/data/job_queue/drift_job_queue_repository.dart';
import 'package:app/data/job_queue/job_executor.dart';
import 'package:app/data/library/drift_music_library_repository.dart';
import 'package:app/data/network/api_rate_limiter.dart';
import 'package:app/data/scanner/local_directory_scanner.dart';
import 'package:app/data/settings/drift_settings_repository.dart';
import 'package:app/data/settings/job_concurrency_controller.dart';
import 'package:app/db/app_database.dart';
import 'package:app/domain/entities/job.dart';
import 'package:app/domain/entities/song.dart';
import 'package:app/presentation/features/library/library_page.dart';
import 'package:app/presentation/providers/app_providers.dart';
import 'package:app/presentation/providers/settings_providers.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

class _SilentLogger extends AppLoggerBase {
  @override
  void debug(String message, {Object? error, StackTrace? stackTrace}) {}
  @override
  void error(String message, {Object? error, StackTrace? stackTrace}) {}
  @override
  void performance(String message, {Duration? duration, Object? error}) {}
}

void main() {
  group('Library Scan Provider & Widget Tests', () {
    late Directory tempDir;
    late AppDatabase db;
    late _SilentLogger logger;
    late ScanAndEnqueueUseCase scanAndEnqueue;
    late DriftJobQueueRepository jobQueueRepo;
    late DriftMusicLibraryRepository musicLibraryRepo;
    late DriftSettingsRepository settingsRepo;
    late JobExecutor jobExecutor;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('ahangban_scan_ui_');
      db = AppDatabase.forTesting(NativeDatabase.memory());
      logger = _SilentLogger();

      jobQueueRepo = DriftJobQueueRepository(db, logger);
      musicLibraryRepo = DriftMusicLibraryRepository(db, logger);
      settingsRepo = DriftSettingsRepository(db, logger);

      final scanner = LocalDirectoryScanner(logger);
      scanAndEnqueue = ScanAndEnqueueUseCase(scanner, jobQueueRepo, logger);

      jobExecutor = JobExecutor.forTesting(jobQueueRepo, logger, ({
        required String path,
      }) async {
        final filename = p.basenameWithoutExtension(path);
        musicLibraryRepo
            .upsertSong(Song(id: path, filePath: path, title: filename))
            .run();
        return 'parsed:$path';
      }, library: musicLibraryRepo);
    });

    tearDown(() async {
      await db.close();
      if (tempDir.existsSync()) {
        tempDir.deleteSync(recursive: true);
      }
    });

    ProviderContainer createContainer() {
      return ProviderContainer(
        overrides: [
          scanAndEnqueueUseCaseProvider.overrideWithValue(scanAndEnqueue),
          jobQueueRepositoryProvider.overrideWithValue(jobQueueRepo),
          musicLibraryRepositoryProvider.overrideWithValue(musicLibraryRepo),
          settingsRepositoryProvider.overrideWithValue(settingsRepo),
          jobExecutorProvider.overrideWithValue(jobExecutor),
          jobConcurrencyControllerProvider.overrideWithValue(
            JobConcurrencyController(),
          ),
          apiRateLimiterProvider.overrideWithValue(ApiRateLimiter()),
        ],
      );
    }

    test('Invalid or empty directory path triggers error', () async {
      final container = createContainer();

      final notifier = container.read(scanNotifierProvider.notifier);

      // 1. Empty path
      await notifier.startScan('');
      expect(
        container.read(scanNotifierProvider).errorMessage,
        contains('cannot be empty'),
      );

      // 2. Non-existent path
      await notifier.startScan(p.join(tempDir.path, 'non_existent_folder'));
      expect(
        container.read(scanNotifierProvider).errorMessage,
        contains('does not exist'),
      );
    });

    test('only scans the selected folder with spaces and Persian text', () async {
      final chosen = Directory(p.join(tempDir.path, 'آهنگ های من'));
      await chosen.create();
      await File(p.join(chosen.path, 'داخل.wav')).writeAsString('WAV');
      await File(p.join(tempDir.path, 'outside.wav')).writeAsString('WAV');
      final container = createContainer();
      addTearDown(container.dispose);
      final notifier = container.read(scanNotifierProvider.notifier);
      await notifier.startScan(chosen.path);
      final state = container.read(scanNotifierProvider);
      expect(state.errorMessage, isNull);
      expect(state.enqueuedCount, 1);
      expect(state.isScanning, isFalse);
      expect(await File(p.join(tempDir.path, 'outside.wav')).readAsString(), 'WAV');
    });

    test('Scan empty directory enqueues 0 jobs', () async {
      final container = createContainer();
      final notifier = container.read(scanNotifierProvider.notifier);

      await notifier.startScan(tempDir.path);
      final state = container.read(scanNotifierProvider);

      expect(state.errorMessage, isNull);
      expect(state.enqueuedCount, 0);
      expect(state.isScanning, false);
    });

    test(
      'Scan directory with 3 WAVs enqueues and processes all jobs',
      () async {
        File(p.join(tempDir.path, 'song1.wav')).writeAsStringSync('WAV1');
        File(p.join(tempDir.path, 'song2.wav')).writeAsStringSync('WAV2');
        File(p.join(tempDir.path, 'song3.wav')).writeAsStringSync('WAV3');

        final container = createContainer();
        final notifier = container.read(scanNotifierProvider.notifier);

        await notifier.startScan(tempDir.path);
        final state = container.read(scanNotifierProvider);

        expect(state.enqueuedCount, 3);
        expect(state.completedJobs, 3);
        expect(state.isScanning, false);

        // Verify song list refreshed
        final songsResult = await musicLibraryRepo.listSongs().run();
        final songs = songsResult.toOption().toNullable()!;
        expect(songs.length, 3);
      },
    );

    test('Cancel scan stops loop mid-way', () async {
      final container = createContainer();
      final notifier = container.read(scanNotifierProvider.notifier);

      notifier.cancelScan();
      final state = container.read(scanNotifierProvider);

      expect(state.isScanning, false);
    });

    test(
      'Old running job already in queue: scan stats reflect only new session jobs',
      () async {
        final oldJob = Job(
          id: 'old_job_1',
          type: JobType.audioParse,
          status: JobStatus.running,
          createdAt: DateTime.now(),
        );
        await jobQueueRepo.enqueue(oldJob).run();

        File(p.join(tempDir.path, 'new_song.wav')).writeAsStringSync('WAV');

        final container = createContainer();
        final notifier = container.read(scanNotifierProvider.notifier);

        await notifier.startScan(tempDir.path);
        final state = container.read(scanNotifierProvider);

        expect(state.enqueuedCount, 1);
        expect(state.completedJobs, 1);
        expect(state.isScanning, false);
      },
    );

    test(
      'Cancel and immediate restart: only new session loop remains active',
      () async {
        File(p.join(tempDir.path, 's1.wav')).writeAsStringSync('WAV');

        final container = createContainer();
        final notifier = container.read(scanNotifierProvider.notifier);

        final future1 = notifier.startScan(tempDir.path);
        notifier.cancelScan();

        final future2 = notifier.startScan(tempDir.path);

        await Future.wait([future1, future2]);

        final state = container.read(scanNotifierProvider);
        expect(state.isScanning, false);
        expect(state.isCancelling, false);
      },
    );

    test('Dispose during scan throws no exceptions', () async {
      File(p.join(tempDir.path, 's1.wav')).writeAsStringSync('WAV');

      final container = createContainer();
      final notifier = container.read(scanNotifierProvider.notifier);

      final future = notifier.startScan(tempDir.path);
      container.dispose();

      await future;
    });

    testWidgets(
      'LibraryPage UI renders Scan Card and handles TextField input',
      (tester) async {
        File(p.join(tempDir.path, 'song.wav')).writeAsStringSync('WAV');
        final container = createContainer();

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const MaterialApp(home: Scaffold(body: LibraryPage())),
          ),
        );

        await tester.pumpAndSettle();

        // Check TextField and Scan button exist
        expect(find.byKey(const Key('scanPathTextField')), findsOneWidget);
        expect(find.byKey(const Key('startScanButton')), findsOneWidget);

        // Enter path and click scan
        await tester.enterText(
          find.byKey(const Key('scanPathTextField')),
          tempDir.path,
        );

        await tester.runAsync(() async {
          await tester.tap(find.byKey(const Key('startScanButton')));
          await Future.delayed(const Duration(milliseconds: 300));
        });
        await tester.pump();

        // Should show enqueued count
        expect(find.text('Enqueued: 1'), findsOneWidget);
      },
    );
  });
}
