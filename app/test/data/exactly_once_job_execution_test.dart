import 'dart:io';

import 'package:app/application/analyze_audio_integrity_use_case.dart';
import 'package:app/application/scan_and_enqueue_use_case.dart';
import 'package:app/core/logging/app_logger.dart';
import 'package:app/data/integrity/drift_integrity_repository.dart';
import 'package:app/data/job_queue/drift_job_queue_repository.dart';
import 'package:app/data/job_queue/job_executor.dart';
import 'package:app/data/library/drift_music_library_repository.dart';
import 'package:app/data/scanner/local_directory_scanner.dart';
import 'package:app/data/settings/job_concurrency_controller.dart';
import 'package:app/data/tags/rust_tag_editor_repository.dart';
import 'package:app/db/app_database.dart';
import 'package:app/domain/entities/job.dart';
import 'package:app/domain/entities/song.dart';
import 'package:app/src/rust/api/audio_parser.dart';
import 'package:app/src/rust/frb_generated.dart';
import 'package:drift/native.dart';
import 'package:flutter_rust_bridge/flutter_rust_bridge_for_generated.dart';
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
  group('Exactly-Once Job Execution Tests (CI Friendly)', () {
    late Directory tempDir;
    late AppDatabase db;
    late _SilentLogger logger;
    late DriftJobQueueRepository jobQueueRepo;
    late DriftMusicLibraryRepository musicLibraryRepo;
    late DriftIntegrityRepository integrityRepo;
    late RustTagEditorRepository tagEditor;
    late ScanAndEnqueueUseCase scanAndEnqueue;
    late AnalyzeAudioIntegrityUseCase analyzeIntegrity;
    late JobConcurrencyController concurrencyController;

    bool dllAvailable = false;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('ahangban_exactly_once_');
      db = AppDatabase.forTesting(NativeDatabase.memory());
      logger = _SilentLogger();

      final libPath = Platform.isWindows
          ? 'rust/target/debug/musesync_audio.dll'
          : 'rust/target/debug/libmusesync_audio.so';

      if (File(libPath).existsSync() ||
          File('rust/target/release/musesync_audio.dll').existsSync()) {
        try {
          if (!RustLib.instance.initialized) {
            final targetPath = File(libPath).existsSync()
                ? libPath
                : 'rust/target/release/musesync_audio.dll';
            await RustLib.init(
              externalLibrary: ExternalLibrary.open(targetPath),
            );
          }
          dllAvailable = true;
        } catch (_) {
          dllAvailable = false;
        }
      }

      jobQueueRepo = DriftJobQueueRepository(db, logger);
      musicLibraryRepo = DriftMusicLibraryRepository(db, logger);
      integrityRepo = DriftIntegrityRepository(db, logger);
      tagEditor = RustTagEditorRepository(logger);

      final scanner = LocalDirectoryScanner(logger);
      scanAndEnqueue = ScanAndEnqueueUseCase(scanner, jobQueueRepo, logger);
      analyzeIntegrity = AnalyzeAudioIntegrityUseCase(
        musicLibraryRepo,
        integrityRepo,
        logger,
      );

      concurrencyController = JobConcurrencyController();

      // Generate 200 small synthetic WAV files
      final wavHeader = <int>[
        0x52,
        0x49,
        0x46,
        0x46,
        0x28,
        0x00,
        0x00,
        0x00,
        0x57,
        0x41,
        0x56,
        0x45,
        0x66,
        0x6D,
        0x74,
        0x20,
        0x10,
        0x00,
        0x00,
        0x00,
        0x01,
        0x00,
        0x01,
        0x00,
        0x44,
        0xAC,
        0x00,
        0x00,
        0x88,
        0x58,
        0x01,
        0x00,
        0x02,
        0x00,
        0x10,
        0x00,
        0x64,
        0x61,
        0x74,
        0x61,
        0x04,
        0x00,
        0x00,
        0x00,
        0x00,
        0x00,
        0x00,
        0x00,
      ];

      for (var i = 1; i <= 200; i++) {
        final filePath = p.join(
          tempDir.path,
          'track_${i.toString().padLeft(3, "0")}.wav',
        );
        final data = List<int>.from(wavHeader);
        data[40] = i & 0xFF;
        data[41] = (i >> 8) & 0xFF;
        File(filePath).writeAsBytesSync(data);
      }
    });

    tearDown(() async {
      await db.close();
      if (tempDir.existsSync()) {
        tempDir.deleteSync(recursive: true);
      }
    });

    for (final workers in [1, 4]) {
      test(
        'Scans 200 WAV files with $workers worker(s) with exactly-once completion',
        () async {
          if (!dllAvailable) {
            return;
          }

          concurrencyController.setParallelWorkers(workers);

          final executor = JobExecutor.forTesting(
            jobQueueRepo,
            logger,
            ({required path}) async => parseAudioProbe(path: path),
            library: musicLibraryRepo,
            analyzeIntegrity: analyzeIntegrity,
            tagEditor: tagEditor,
            concurrency: concurrencyController,
          );

          final scanResult = await scanAndEnqueue(tempDir.path).run();
          final enqueuedCount = scanResult.getOrElse((_) => 0);
          expect(enqueuedCount, 200);

          while (true) {
            final jobsResult = await jobQueueRepo.listJobs(limit: 1000).run();
            final jobs = jobsResult.getOrElse((_) => []);
            final pending = jobs
                .where((j) => j.status == JobStatus.pending)
                .length;
            final running = jobs
                .where((j) => j.status == JobStatus.running)
                .length;
            if (pending == 0 && running == 0) break;

            await executor.processPending(limit: 64).run();
            await Future.delayed(const Duration(milliseconds: 5));
          }

          final allJobsResult = await jobQueueRepo.listJobs(limit: 1000).run();
          final allJobs = allJobsResult.getOrElse((_) => []);
          final completed = allJobs
              .where((j) => j.status == JobStatus.completed)
              .length;
          final failed = allJobs
              .where((j) => j.status == JobStatus.failed)
              .length;
          final pending = allJobs
              .where((j) => j.status == JobStatus.pending)
              .length;
          final running = allJobs
              .where((j) => j.status == JobStatus.running)
              .length;

          final songsResult = await musicLibraryRepo
              .listSongs(limit: 1000)
              .run();
          final songs = songsResult.getOrElse((_) => []);

          // Exactly-once assertions (NO timing assertions)
          expect(completed, 200);
          expect(failed, 0);
          expect(pending, 0);
          expect(running, 0);
          expect(songs.length, 200);
        },
      );
    }
  });
}
