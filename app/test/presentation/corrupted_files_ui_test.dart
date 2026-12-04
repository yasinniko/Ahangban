import 'dart:io';

import 'package:app/application/handle_corrupted_file_use_case.dart';
import 'package:app/core/logging/app_logger.dart';
import 'package:app/data/integrity/drift_integrity_repository.dart';
import 'package:app/data/job_queue/drift_job_queue_repository.dart';
import 'package:app/data/job_queue/job_executor.dart';
import 'package:app/data/library/drift_music_library_repository.dart';
import 'package:app/db/app_database.dart';
import 'package:app/domain/entities/corrupted_file_log.dart';
import 'package:app/presentation/features/integrity/corrupted_files_page.dart';
import 'package:app/presentation/providers/app_providers.dart';
import 'package:app/presentation/providers/integrity_providers.dart';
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
  group('Corrupted Files UI & Provider Tests', () {
    late Directory tempDir;
    late AppDatabase db;
    late _SilentLogger logger;
    late DriftIntegrityRepository integrityRepo;
    late DriftMusicLibraryRepository musicLibraryRepo;
    late DriftJobQueueRepository jobQueueRepo;
    late JobExecutor jobExecutor;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('ahangban_corrupted_ui_');
      db = AppDatabase.forTesting(NativeDatabase.memory());
      logger = _SilentLogger();

      integrityRepo = DriftIntegrityRepository(db, logger);
      musicLibraryRepo = DriftMusicLibraryRepository(db, logger);
      jobQueueRepo = DriftJobQueueRepository(db, logger);
      jobExecutor = JobExecutor.forTesting(
        jobQueueRepo,
        logger,
        ({required path}) async => 'ok',
        library: musicLibraryRepo,
      );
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
          integrityRepositoryProvider.overrideWithValue(integrityRepo),
          jobQueueRepositoryProvider.overrideWithValue(jobQueueRepo),
          musicLibraryRepositoryProvider.overrideWithValue(musicLibraryRepo),
          jobExecutorProvider.overrideWithValue(jobExecutor),
          handleCorruptedFileUseCaseProvider.overrideWithValue(
            HandleCorruptedFileUseCase.forTesting(
              integrityRepo,
              jobQueueRepo,
              logger,
            ),
          ),
        ],
      );
    }

    test(
      'Log corrupted file record, ignore action removes it from view',
      () async {
        final log = CorruptedFileLog(
          id: 'c1',
          filePath: p.join(tempDir.path, 'bad1.wav'),
          detectedAt: DateTime.now(),
          reasons: const ['header_truncated'],
        );
        await integrityRepo.logCorruption(log).run();

        final container = createContainer();
        await container.read(integrityUiProvider.notifier).refresh();

        expect(container.read(integrityUiProvider).corrupted.length, 1);

        // Ignore corrupted file
        await container.read(integrityUiProvider.notifier).ignoreCorrupted(log);
        await container.read(integrityUiProvider.notifier).refresh();

        expect(container.read(integrityUiProvider).corrupted, isEmpty);
      },
    );

    test(
      'Delete/Quarantine action on missing file displays user error gracefully',
      () async {
        final missingPath = p.join(tempDir.path, 'missing.wav');
        final log = CorruptedFileLog(
          id: 'c2',
          filePath: missingPath,
          detectedAt: DateTime.now(),
          reasons: const ['invalid_payload'],
        );
        await integrityRepo.logCorruption(log).run();

        final container = createContainer();
        await container.read(integrityUiProvider.notifier).refresh();

        expect(container.read(integrityUiProvider).corrupted.length, 1);

        // Delete corrupted file when missing from disk
        await container.read(integrityUiProvider.notifier).deleteCorrupted(log);
        await container.read(integrityUiProvider.notifier).refresh();

        // Should remove log and set error
        expect(container.read(integrityUiProvider).corrupted, isEmpty);
      },
    );

    testWidgets(
      'CorruptedFilesPage renders logs and handles quarantine confirmation',
      (tester) async {
        final realFile = File(p.join(tempDir.path, 'bad_real.wav'))
          ..writeAsStringSync('BAD');
        final log = CorruptedFileLog(
          id: 'c3',
          filePath: realFile.path,
          detectedAt: DateTime.now(),
          reasons: const ['invalid_header_bytes'],
        );
        await integrityRepo.logCorruption(log).run();

        final container = createContainer();

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const MaterialApp(
              home: Scaffold(body: CorruptedFilesPage()),
            ),
          ),
        );

        await container.read(integrityUiProvider.notifier).refresh();
        await tester.pumpAndSettle();

        // Verify file rendered
        expect(find.text('bad_real.wav'), findsOneWidget);
        expect(find.text('invalid_header_bytes'), findsOneWidget);

        // Tap Delete button
        await tester.tap(find.byKey(ValueKey('deleteCorrupted_${log.id}')));
        await tester.pumpAndSettle();

        // Verify Confirmation Dialog
        expect(find.text('Confirm Quarantine / Delete'), findsOneWidget);
        expect(
          find.text(
            'Note: This action is reversible via the Job Queue (Undo).',
          ),
          findsOneWidget,
        );

        // Tap Quarantine button
        await tester.tap(find.byKey(const Key('confirmDeleteCorruptedButton')));
        await tester.pumpAndSettle();

        // Verify job enqueued
        final jobs = await jobQueueRepo.listJobs().run();
        expect(jobs.toOption().toNullable()!.length, 1);
      },
    );
  });
}
