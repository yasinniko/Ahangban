import 'dart:io';

import 'package:app/application/backup_database_use_case.dart';
import 'package:app/application/export_logs_use_case.dart';
import 'package:app/core/logging/app_logger.dart';
import 'package:app/data/dashboard/drift_dashboard_repository.dart';
import 'package:app/data/job_queue/drift_job_queue_repository.dart';
import 'package:app/data/job_queue/job_executor.dart';
import 'package:app/data/library/drift_music_library_repository.dart';
import 'package:app/data/network/api_rate_limiter.dart';
import 'package:app/data/settings/drift_settings_repository.dart';
import 'package:app/data/settings/job_concurrency_controller.dart';
import 'package:app/db/app_database.dart';
import 'package:app/domain/entities/app_settings.dart';
import 'package:app/domain/entities/job.dart';
import 'package:app/domain/entities/log_entry.dart';
import 'package:app/domain/entities/song.dart';
import 'package:drift/native.dart';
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

class _BufferLogger extends AppLoggerBase {
  final entries = <LogEntry>[];

  @override
  void debug(String message, {Object? error, StackTrace? stackTrace}) {
    entries.add(
      LogEntry(
        timestamp: DateTime.now().toUtc(),
        severity: LogSeverity.debug,
        message: message,
      ),
    );
  }

  @override
  void error(String message, {Object? error, StackTrace? stackTrace}) {
    entries.add(
      LogEntry(
        timestamp: DateTime.now().toUtc(),
        severity: LogSeverity.error,
        message: message,
        error: error?.toString(),
      ),
    );
  }

  @override
  void performance(String message, {Duration? duration, Object? error}) {
    entries.add(
      LogEntry(
        timestamp: DateTime.now().toUtc(),
        severity: LogSeverity.performance,
        message: message,
      ),
    );
  }

  @override
  List<LogEntry> recentEntries({int limit = 500}) =>
      entries.reversed.take(limit).toList(growable: false);
}

void main() {
  late AppDatabase db;
  late DriftSettingsRepository settings;
  late DriftDashboardRepository dashboard;
  late DriftJobQueueRepository queue;
  late DriftMusicLibraryRepository library;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    settings = DriftSettingsRepository(db, _SilentLogger());
    dashboard = DriftDashboardRepository(db, _SilentLogger());
    queue = DriftJobQueueRepository(db, _SilentLogger());
    library = DriftMusicLibraryRepository(db, _SilentLogger());
  });

  tearDown(() async {
    await db.close();
  });

  group('Settings + concurrency', () {
    test('persists and reloads AppSettings', () async {
      final saved = await settings
          .save(
            const AppSettings(
              themeMode: 'dark',
              parallelWorkerCount: 5,
              musicBrainzMinIntervalMs: 1500,
              acoustIdMinIntervalMs: 400,
              defaultFileNameTemplate: '%artist%/%title%',
            ),
          )
          .run();
      expect(saved.isRight(), isTrue);

      final loaded = await settings.load().run();
      loaded.match(
        (_) => fail('expected Right'),
        (s) {
          expect(s.themeMode, 'dark');
          expect(s.parallelWorkerCount, 5);
          expect(s.musicBrainzMinIntervalMs, 1500);
          expect(s.defaultFileNameTemplate, '%artist%/%title%');
        },
      );
    });

    test('JobConcurrencyController updates JobExecutor without restart',
        () async {
      final gate = JobConcurrencyController()..setParallelWorkers(1);

      for (var i = 0; i < 4; i++) {
        await queue
            .enqueue(
              Job(
                id: 'j$i',
                type: JobType.audioParse,
                status: JobStatus.pending,
                createdAt: DateTime.now().toUtc(),
                payload: const {'filePath': '/tmp/a.mp3'},
              ),
            )
            .run();
      }

      final executor = JobExecutor.forTesting(
        queue,
        _SilentLogger(),
        ({required String path}) async => 'ok:$path',
        concurrency: gate,
      );

      // Start with 1 worker — still processes all, but concurrency gate is live.
      expect(gate.parallelWorkers, 1);
      gate.setParallelWorkers(4);
      expect(gate.parallelWorkers, 4);

      final processed =
          await executor.processPending(limit: 4, concurrency: 4).run();
      expect(
        processed.getOrElse((l) => throw StateError(l.message)),
        4,
      );
    });

    test('ApiRateLimiter.configure overrides intervals', () {
      final limiter = ApiRateLimiter();
      expect(
        limiter.intervalFor('musicbrainz'),
        const Duration(milliseconds: 1100),
      );
      limiter.configure(musicBrainzMinIntervalMs: 2000);
      expect(
        limiter.intervalFor('musicbrainz'),
        const Duration(milliseconds: 2000),
      );
    });
  });

  group('Dashboard stats', () {
    test('returns SQL counts without loading full collections', () async {
      await library
          .upsertSong(
            Song(
              id: 's1',
              filePath: '/a.mp3',
              title: 'Known',
              artistId: 'ar1',
            ),
          )
          .run();
      await library
          .upsertSong(
            Song(
              id: 's2',
              filePath: '/b.mp3',
              title: '',
            ),
          )
          .run();
      await queue
          .enqueue(
            Job(
              id: 'p1',
              type: JobType.audioParse,
              status: JobStatus.pending,
              createdAt: DateTime.now().toUtc(),
            ),
          )
          .run();

      final stats = await dashboard.loadStats().run();
      stats.match(
        (_) => fail('expected Right'),
        (s) {
          expect(s.totalSongs, 2);
          expect(s.missingTags, greaterThanOrEqualTo(1));
          expect(s.pendingJobs, 1);
        },
      );
    });
  });

  group('Logs export', () {
    test('writes a zip archive of log lines', () async {
      final logger = _BufferLogger()
        ..debug('hello')
        ..error('boom', error: 'x');
      final dir = await Directory.systemTemp.createTemp('musesync-logs-');
      final zipPath = p.join(dir.path, 'logs.zip');

      final result = await ExportLogsUseCase(logger)
          .call(destinationZipPath: zipPath)
          .run();
      expect(result.isRight(), isTrue);
      expect(File(zipPath).existsSync(), isTrue);
      expect(File(zipPath).lengthSync(), greaterThan(0));

      await dir.delete(recursive: true);
    });
  });

  group('Database backup', () {
    test('rejects an existing destination without changing its bytes', () async {
      final dir = await Directory.systemTemp.createTemp('ahangban-backup-');
      addTearDown(() => dir.delete(recursive: true));
      final file = File(p.join(dir.path, 'existing.sqlite'));
      await file.writeAsString('preserve me');

      final result = await BackupDatabaseUseCase(db, _SilentLogger())
          .call(destinationPath: file.path)
          .run();
      expect(result.isLeft(), isTrue);
      expect(await file.readAsString(), 'preserve me');
    });

    test('VACUUM INTO creates a readable backup file', () async {
      await settings.save(const AppSettings(themeMode: 'light')).run();
      final dir = await Directory.systemTemp.createTemp('musesync-bak-');
      final dest = p.join(dir.path, 'backup.sqlite');

      final result = await BackupDatabaseUseCase(db, _SilentLogger())
          .call(destinationPath: dest)
          .run();
      expect(result.isRight(), isTrue);
      expect(File(dest).existsSync(), isTrue);
      expect(File(dest).lengthSync(), greaterThan(0));

      await dir.delete(recursive: true);
    });
  });
}
