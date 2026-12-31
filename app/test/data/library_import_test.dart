import 'dart:async';
import 'dart:io';

import 'package:app/application/library_import_coordinator.dart';
import 'package:app/application/scan_and_enqueue_use_case.dart';
import 'package:app/core/errors/app_failure.dart';
import 'package:app/core/logging/app_logger.dart';
import 'package:app/data/imports/drift_import_repository.dart';
import 'package:app/data/job_queue/drift_job_queue_repository.dart';
import 'package:app/data/job_queue/job_executor.dart';
import 'package:app/data/library/drift_music_library_repository.dart';
import 'package:app/data/scanner/local_directory_scanner.dart';
import 'package:app/db/app_database.dart';
import 'package:app/domain/entities/import_session.dart';
import 'package:app/domain/entities/job.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

class _Silent extends AppLoggerBase {
  @override
  void debug(String message, {Object? error, StackTrace? stackTrace}) {}
  @override
  void error(String message, {Object? error, StackTrace? stackTrace}) {}
  @override
  void performance(String message, {Duration? duration, Object? error}) {}
}

class _SyntheticErrorScanner extends LocalDirectoryScanner {
  _SyntheticErrorScanner(super.logger, this.entries);
  final List<Discovery> entries;
  @override
  Stream<Discovery> discover(String rootPath) => Stream.fromIterable(entries);
}

void main() {
  late Directory root;
  late AppDatabase db;
  late DriftJobQueueRepository queue;
  late DriftImportRepository imports;
  late DriftMusicLibraryRepository library;
  late ScanAndEnqueueUseCase scanner;
  final logger = _Silent();

  void bind(AppDatabase value, {LocalDirectoryScanner? source}) {
    db = value;
    queue = DriftJobQueueRepository(db, logger);
    imports = DriftImportRepository(db);
    library = DriftMusicLibraryRepository(db, logger);
    scanner = ScanAndEnqueueUseCase(
      source ?? LocalDirectoryScanner(logger),
      imports,
      logger,
    );
  }

  LibraryImportCoordinator pump({AudioProbeFn? probe}) {
    final executor = JobExecutor.forTesting(
      queue,
      logger,
      probe ??
          ({required String path}) async {
            if (!await File(path).exists()) {
              throw const CorruptionFailure('missing file');
            }
            return 'synthetic validated';
          },
      library: library,
    );
    return LibraryImportCoordinator(imports, scanner, executor, queue, logger);
  }

  Future<File> file(String name) => File(
    '${root.path}/$name',
  ).writeAsBytes([82, 73, 70, 70, 0, 0, 0, 0, 87, 65, 86, 69]);

  setUp(() async {
    root = await Directory.systemTemp.createTemp('ahangban_import_');
    bind(AppDatabase.forTesting(NativeDatabase.memory()));
  });
  tearDown(() async {
    await db.close();
    await root.delete(recursive: true);
  });

  test('empty folder completes with persisted zero counters', () async {
    final coordinator = pump();
    final seed = await coordinator.start(root.path);
    await coordinator.kick();
    final session = await imports.get(seed.id);
    expect(session.state, ImportState.completed);
    expect(
      [
        session.total,
        session.discovered,
        session.queued,
        session.processed,
        session.skipped,
        session.failed,
      ],
      [0, 0, 0, 0, 0, 0],
    );
    expect(session.scanComplete, isTrue);
  });

  test(
    '2048 files stream, process, and rescan without duplicate jobs or songs',
    () async {
      for (var i = 0; i < 2048; i++) {
        await file('synthetic_$i.wav');
      }
      await File('${root.path}/note.txt').writeAsString('not music');
      final coordinator = pump();
      final seed = await coordinator.start(root.path);
      await coordinator.kick();
      final result = await imports.get(seed.id);
      expect(result.state, ImportState.completed);
      expect(
        [
          result.total,
          result.discovered,
          result.queued,
          result.processed,
          result.skipped,
          result.failed,
        ],
        [2049, 2048, 2048, 2048, 1, 0],
      );
      final next = await coordinator.start(root.path);
      await coordinator.kick();
      final replay = await imports.get(next.id);
      expect(
        [replay.total, replay.queued, replay.skipped, replay.processed],
        [2049, 0, 2049, 0],
      );
      expect(
        (await queue.listJobs(limit: 3000).run()).getOrElse((_) => []).length,
        2048,
      );
      expect(
        (await library.listSongs(limit: 3000).run())
            .getOrElse((_) => [])
            .length,
        2048,
      );
    },
    timeout: const Timeout(Duration(minutes: 3)),
  );

  test('concurrent independent scanners deduplicate same path', () async {
    await file('same.wav');
    final first = await imports.create(root.path),
        second = await imports.create(root.path);
    await Future.wait([
      scanner.scanSession(first.id),
      scanner.scanSession(second.id),
    ]);
    final a = await imports.get(first.id), b = await imports.get(second.id);
    expect(a.id, isNot(b.id));
    expect(a.queued + b.queued, 1);
    expect(a.skipped + b.skipped, 1);
    final coordinator = pump();
    await coordinator.kick();
    expect((await library.listSongs().run()).getOrElse((_) => []).length, 1);
    expect((await imports.get(a.id)).state, ImportState.completed);
    expect((await imports.get(b.id)).state, ImportState.completed);
  });

  test(
    'bad header and removed file fail individual jobs and session completes',
    () async {
      final bad = File('${root.path}/bad.wav');
      await bad.writeAsString('invalid');
      final removed = await file('removed.wav');
      final session = await imports.create(root.path);
      await scanner.scanSession(session.id);
      await removed.delete();
      final coordinator = pump(probe: inspectImportAudio);
      await coordinator.kick();
      final result = await imports.get(session.id);
      expect([result.processed, result.failed], [0, 2]);
      expect(result.state, ImportState.completed);
      expect(
        (await library.listSongs().run()).getOrElse((_) => []).isEmpty,
        isTrue,
      );
    },
  );

  test(
    'header failures persist distinct messages without changing media',
    () async {
      final fixtures = <String, (List<int>, String)>{
        'empty.mp3': ([], 'empty (0 bytes)'),
        'unknown.mp3': (
          'not audio'.codeUnits,
          'Unknown or invalid audio header',
        ),
        'ogg.mp3': ('OggS'.codeUnits, 'does not match the Ogg header'),
        'flac.mp3': ('fLaC'.codeUnits, 'does not match the FLAC header'),
      };
      for (final entry in fixtures.entries) {
        await File('${root.path}/${entry.key}').writeAsBytes(entry.value.$1);
      }
      final coordinator = pump(probe: inspectImportAudio);
      final seed = await coordinator.start(root.path);
      await coordinator.kick();
      final result = await imports.get(seed.id);
      expect([result.processed, result.failed], [0, 4]);
      expect(result.state, ImportState.completed);
      final jobs = (await queue.listJobs(status: JobStatus.failed).run())
          .getOrElse((failure) => throw failure);
      expect(jobs.length, 4);
      for (final entry in fixtures.entries) {
        expect(
          jobs.where(
            (job) => job.errorMessage?.contains(entry.value.$2) ?? false,
          ),
          hasLength(1),
        );
        expect(
          await File('${root.path}/${entry.key}').readAsBytes(),
          entry.value.$1,
        );
      }
      expect((await library.listSongs().run()).getOrElse((_) => []), isEmpty);
    },
  );

  test(
    'rename after discovery fails old job and permits a new import of the new path',
    () async {
      final original = await file('old.wav');
      final session = await imports.create(root.path);
      await scanner.scanSession(session.id);
      await original.rename('${root.path}/new.wav');
      final coordinator = pump();
      await coordinator.kick();
      final first = await imports.get(session.id);
      expect(first.state, ImportState.completed);
      expect(first.failed, 1);
      final newSession = await coordinator.start(root.path);
      await coordinator.kick();
      expect((await imports.get(newSession.id)).processed, 1);
      expect(
        (await library.listSongs().run()).getOrElse((_) => []).single.filePath,
        endsWith('new.wav'),
      );
    },
  );

  test(
    'a new explicit import can retry a previously cancelled path after release',
    () async {
      await file('retry.wav');
      final session = await imports.create(root.path);
      await scanner.scanSession(session.id);
      await imports.cancel(session.id);
      final coordinator = pump();
      final newSession = await coordinator.start(root.path);
      await coordinator.kick();
      expect((await imports.get(session.id)).cancelled, 1);
      expect((await imports.get(newSession.id)).processed, 1);
      expect((await library.listSongs().run()).getOrElse((_) => []).length, 1);
      expect(
        (await queue.listJobs(limit: 10).run()).getOrElse((_) => []).length,
        2,
      );
    },
  );

  test(
    'inaccessible descendant diagnostic does not suppress siblings',
    () async {
      final ok = await file('ok.wav');
      scanner = ScanAndEnqueueUseCase(
        _SyntheticErrorScanner(logger, [
          Discovery.issue('${root.path}/denied', 'Permission denied'),
          Discovery.file(ok.path, true),
        ]),
        imports,
        logger,
      );
      final coordinator = pump();
      final session = await coordinator.start(root.path);
      await coordinator.kick();
      final result = await imports.get(session.id);
      expect(
        [result.scanErrors, result.total, result.queued, result.processed],
        [1, 1, 1, 1],
      );
      expect(result.state, ImportState.completed);
    },
  );

  test(
    'actual unreadable Linux subfolder is reported while sibling is discovered',
    () async {
      final denied = Directory('${root.path}/denied')..createSync();
      await File('${denied.path}/hidden.wav').writeAsString('x');
      await file('ok.wav');
      final result = await Process.run('chmod', ['000', denied.path]);
      expect(result.exitCode, 0);
      try {
        final events = await LocalDirectoryScanner(
          logger,
        ).discover(root.path).toList();
        expect(
          events.any((e) => e.error != null && e.path == denied.path),
          isTrue,
        );
        expect(
          events.any((e) => e.supported && e.path.endsWith('ok.wav')),
          isTrue,
        );
      } finally {
        await Process.run('chmod', ['700', denied.path]);
      }
    },
    skip:
        !Platform.isLinux ||
            (Platform.isLinux &&
                Process.runSync('id', ['-u']).stdout.toString().trim() == '0')
        ? 'Requires a non-root Linux filesystem permission test'
        : false,
  );

  test('pause/resume discovery recounts each path once', () async {
    final f = await file('one.wav');
    await file('two.wav');
    final session = await imports.create(root.path);
    final token = (await imports.claimScan(session.id))!;
    expect(
      await imports.record(session.id, token, Discovery.file(f.path, true)),
      isTrue,
    );
    await imports.pause(session.id);
    expect(
      await imports.record(session.id, token, Discovery.file(f.path, true)),
      isFalse,
    );
    await imports.resume(session.id);
    expect(await imports.claimScan(session.id), isNull);
    await imports.releaseScan(session.id, token);
    await scanner.scanSession(session.id);
    final result = await imports.get(session.id);
    expect([result.total, result.discovered, result.queued], [2, 2, 2]);
  });

  test(
    'session pause and cancel during a real asynchronous job fence song publication',
    () async {
      await file('one.wav');
      final entered = Completer<void>(), release = Completer<void>();
      var calls = 0;
      final coordinator = pump(
        probe: ({required String path}) async {
          calls++;
          entered.complete();
          await release.future;
          return 'ok';
        },
      );
      final initial = await coordinator.start(root.path);
      await entered.future;
      await coordinator.pause(initial.id);
      await coordinator.resume(initial.id);
      await coordinator.cancel(initial.id);
      release.complete();
      await coordinator.kick();
      final result = await imports.get(initial.id);
      expect(result.state, ImportState.cancelled);
      expect(
        [result.cancelled, result.processed, result.failed, calls],
        [1, 0, 0, 1],
      );
      expect(
        (await library.listSongs().run()).getOrElse((_) => []).isEmpty,
        isTrue,
      );
      final jobs = (await queue.listJobs().run()).getOrElse((_) => []);
      expect(jobs.single.status, JobStatus.cancelled);
    },
  );

  test(
    'disk restart replays interrupted scan and worker exactly once',
    () async {
      final f = await file('one.wav');
      await file('two.wav');
      // Keep SQLite outside the scanned folder.
      final dbDir = await Directory.systemTemp.createTemp(
        'ahangban_import_db_',
      );
      final fileDb = File('${dbDir.path}/state.sqlite');
      await db.close();
      bind(AppDatabase.forTesting(NativeDatabase(fileDb)));
      try {
        final session = await imports.create(root.path);
        final scan = (await imports.claimScan(session.id))!;
        await imports.record(session.id, scan, Discovery.file(f.path, true));
        final job = (await queue.listRunnableJobs(sessionId: session.id).run())
            .getOrElse((_) => [])
            .single;
        expect((await queue.claim(job.id).run()).isRight(), isTrue);
        await db.close();
        bind(AppDatabase.forTesting(NativeDatabase(fileDb)));
        expect(
          (await queue.recoverInterruptedJobs().run()).getOrElse((_) => -1),
          1,
        );
        await pump().kick();
        final result = await imports.get(session.id);
        expect([result.queued, result.processed, result.total], [2, 2, 2]);
        expect(result.state, ImportState.completed);
        expect(
          (await library.listSongs().run()).getOrElse((_) => []).length,
          2,
        );
      } finally {
        await db.close();
        await dbDir.delete(recursive: true);
        bind(AppDatabase.forTesting(NativeDatabase.memory()));
      }
    },
  );
}
