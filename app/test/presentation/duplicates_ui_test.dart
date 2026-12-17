import 'package:app/application/resolve_duplicates_use_case.dart';
import 'package:app/core/logging/app_logger.dart';
import 'package:app/data/integrity/drift_integrity_repository.dart';
import 'package:app/data/job_queue/drift_job_queue_repository.dart';
import 'package:app/data/job_queue/job_executor.dart';
import 'package:app/data/library/drift_music_library_repository.dart';
import 'package:app/db/app_database.dart';
import 'package:app/domain/entities/audio_analysis.dart';
import 'package:app/domain/entities/duplicate_group.dart';
import 'package:app/domain/entities/song.dart';
import 'package:app/presentation/features/integrity/duplicates_page.dart';
import 'package:app/presentation/providers/app_providers.dart';
import 'package:app/presentation/providers/integrity_providers.dart';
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
  group('Duplicates UI & Provider Tests', () {
    late AppDatabase db;
    late _SilentLogger logger;
    late DriftIntegrityRepository integrityRepo;
    late DriftMusicLibraryRepository musicLibraryRepo;
    late DriftJobQueueRepository jobQueueRepo;
    late JobExecutor jobExecutor;

    setUp(() async {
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
    });

    ProviderContainer createContainer() {
      return ProviderContainer(
        overrides: [
          integrityRepositoryProvider.overrideWithValue(integrityRepo),
          jobQueueRepositoryProvider.overrideWithValue(jobQueueRepo),
          musicLibraryRepositoryProvider.overrideWithValue(musicLibraryRepo),
          jobExecutorProvider.overrideWithValue(jobExecutor),
          resolveDuplicatesUseCaseProvider.overrideWithValue(
            ResolveDuplicatesUseCase.forTesting(
              integrityRepo,
              musicLibraryRepo,
              jobQueueRepo,
              logger,
            ),
          ),
        ],
      );
    }

    test('Initial state loads empty duplicate groups', () async {
      final container = createContainer();

      await container.read(integrityUiProvider.notifier).refresh();
      final updatedState = container.read(integrityUiProvider);

      expect(updatedState.isLoading, false);
      expect(updatedState.groups, isEmpty);
    });

    test(
      'Low-confidence group (durationBitrate) is rejected by ResolveDuplicatesUseCase',
      () async {
        final s1 = Song(
          id: 's1',
          filePath: '/music/track1.mp3',
          title: 'Track 1',
        );
        final s2 = Song(
          id: 's2',
          filePath: '/music/track2.mp3',
          title: 'Track 2',
        );
        await musicLibraryRepo.upsertSong(s1).run();
        await musicLibraryRepo.upsertSong(s2).run();

        final lowConfGroup = DuplicateGroup(
          id: 'g_low',
          matchStrategy: DuplicateMatchStrategy.durationBitrate,
          createdAt: DateTime.now(),
          members: const [
            DuplicateGroupMember(
              songId: 's1',
              qualityScore: 80,
              isRecommended: true,
            ),
            DuplicateGroupMember(
              songId: 's2',
              qualityScore: 80,
              isRecommended: false,
            ),
          ],
          recommendedSongId: 's1',
        );

        final resolver = ResolveDuplicatesUseCase.forTesting(
          integrityRepo,
          musicLibraryRepo,
          jobQueueRepo,
          logger,
        );

        final result = await resolver
            .resolveGroup(group: lowConfGroup, keepSongId: 's1')
            .run();
        expect(result.isLeft(), true);
        result.match(
          (failure) => expect(
            failure.message,
            contains('Low-confidence duplicate group'),
          ),
          (_) => fail('Should not resolve low-confidence group'),
        );
      },
    );

    testWidgets(
      'Duplicate groups render and resolution shows confirmation dialog',
      (WidgetTester tester) async {
        final container = createContainer();

        // Seed DB with songs and duplicate group
        final s1 = Song(
          id: 's1',
          filePath: '/music/song1.mp3',
          title: 'Song 1',
        );
        final s2 = Song(
          id: 's2',
          filePath: '/music/song2.mp3',
          title: 'Song 1 Duplicate',
        );
        await musicLibraryRepo.upsertSong(s1).run();
        await musicLibraryRepo.upsertSong(s2).run();

        final a1 = AudioAnalysis(
          songId: 's1',
          audioPayloadSha256: 'hash1',
          format: 'mp3',
          analyzedAt: DateTime.now(),
        );
        final a2 = AudioAnalysis(
          songId: 's2',
          audioPayloadSha256: 'hash1',
          format: 'mp3',
          analyzedAt: DateTime.now(),
        );
        await integrityRepo.upsertAnalysis(a1).run();
        await integrityRepo.upsertAnalysis(a2).run();

        final group = DuplicateGroup(
          id: 'g1',
          matchStrategy: DuplicateMatchStrategy.audioHash,
          createdAt: DateTime.now(),
          members: const [
            DuplicateGroupMember(
              songId: 's1',
              qualityScore: 100,
              isRecommended: true,
            ),
            DuplicateGroupMember(
              songId: 's2',
              qualityScore: 80,
              isRecommended: false,
            ),
          ],
          recommendedSongId: 's1',
        );
        await integrityRepo.upsertDuplicateGroup(group).run();

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const MaterialApp(home: Scaffold(body: DuplicatesPage())),
          ),
        );

        // Load initial state
        await container.read(integrityUiProvider.notifier).refresh();
        await tester.pumpAndSettle();

        // Verify group rendered
        expect(find.text('Audio payload hash • 2 files'), findsOneWidget);

        // Tap Resolve button
        await tester.tap(find.text('Resolve'));
        await tester.pumpAndSettle();

        // Verify Confirmation Dialog appears
        expect(find.text('Confirm Quarantine'), findsOneWidget);
        expect(
          find.text(
            'Note: This action is reversible via the Job Queue (Undo).',
          ),
          findsOneWidget,
        );

        // Tap Quarantine button in dialog
        await tester.tap(find.byKey(const Key('confirmQuarantineButton')));
        await tester.pumpAndSettle();

        // Verify job enqueued
        final jobs = await jobQueueRepo.listJobs().run();
        expect(jobs.toOption().toNullable()!.length, 1);
      },
    );
  });
}
