import 'dart:async';
import 'dart:io';

import 'package:app/core/errors/app_failure.dart';
import 'package:app/core/logging/app_logger.dart';
import 'package:app/data/job_queue/drift_job_queue_repository.dart';
import 'package:app/data/job_queue/job_executor.dart';
import 'package:app/data/library/drift_music_library_repository.dart';
import 'package:app/db/app_database.dart';
import 'package:app/domain/entities/job.dart';
import 'package:drift/native.dart';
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
  late AppDatabase db;
  late DriftJobQueueRepository queue;

  Job pendingJob({
    String id = 'job-1',
    JobType type = JobType.audioParse,
    Map<String, String> payload = const {'filePath': '/tmp/a.mp3'},
  }) {
    return Job(
      id: id,
      type: type,
      status: JobStatus.pending,
      createdAt: DateTime.utc(2026, 8, 6),
      payload: payload,
    );
  }

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    queue = DriftJobQueueRepository(db, _SilentLogger());
  });

  tearDown(() async {
    await db.close();
  });

  group('DriftJobQueueRepository', () {
    test('enqueue and getById persist across reads', () async {
      final job = pendingJob();
      final enqueued = await queue.enqueue(job).run();
      expect(enqueued.isRight(), isTrue);

      final loaded = await queue.getById(job.id).run();
      loaded.match((_) => fail('expected Right'), (value) {
        expect(value.id, job.id);
        expect(value.status, JobStatus.pending);
        expect(value.payload['filePath'], '/tmp/a.mp3');
      });
    });

    test('pause/resume/cancel state transitions', () async {
      final job = pendingJob();
      await queue.enqueue(job).run();

      // Atomic pending -> running claim.
      final running = await queue.claim(job.id).run();
      expect(
        running.getOrElse((l) => throw StateError(l.message))!.job.status,
        JobStatus.running,
      );

      final paused = await queue.pause(job.id).run();
      expect(
        paused.getOrElse((l) => throw StateError(l.message)).status,
        JobStatus.paused,
      );

      final resumed = await queue.resume(job.id).run();
      expect(
        resumed.getOrElse((l) => throw StateError(l.message)).status,
        JobStatus.pending,
      );

      final cancelled = await queue.cancel(job.id).run();
      expect(
        cancelled.getOrElse((l) => throw StateError(l.message)).status,
        JobStatus.cancelled,
      );

      final pauseAgain = await queue.pause(job.id).run();
      expect(pauseAgain.isLeft(), isTrue);
      pauseAgain.match(
        (f) => expect(f, isA<JobFailure>()),
        (_) => fail('expected Left'),
      );
    });

    test('markCompleted and markFailed', () async {
      await queue.enqueue(pendingJob(id: 'c1')).run();
      final first = (await queue.claim('c1').run()).getOrElse(
        (l) => throw StateError(l.message),
      )!;
      final done = await queue.complete(first).run();
      expect(
        done.getOrElse((l) => throw StateError(l.message)).status,
        JobStatus.completed,
      );

      await queue.enqueue(pendingJob(id: 'f1')).run();
      final second = (await queue.claim('f1').run()).getOrElse(
        (l) => throw StateError(l.message),
      )!;
      final failed = await queue.fail(second, 'boom').run();
      failed.match((_) => fail('expected Right'), (job) {
        expect(job.status, JobStatus.failed);
        expect(job.errorMessage, 'boom');
      });
    });
  });

  group('JobExecutor', () {
    test('audioParse job calls probe and completes', () async {
      final job = pendingJob(id: 'parse-1');
      await queue.enqueue(job).run();

      var probedPath = '';
      final executor = JobExecutor.forTesting(queue, _SilentLogger(), ({
        required String path,
      }) {
        probedPath = path;
        return 'parsed:$path';
      });

      final result = await executor.execute(job).run();
      expect(result.isRight(), isTrue);
      expect(probedPath, '/tmp/a.mp3');

      final stored = await queue.getById('parse-1').run();
      expect(
        stored.getOrElse((l) => throw StateError(l.message)).status,
        JobStatus.completed,
      );
    });

    test('missing filePath marks job failed', () async {
      final job = pendingJob(id: 'bad-1', payload: const {});
      await queue.enqueue(job).run();

      final executor = JobExecutor.forTesting(
        queue,
        _SilentLogger(),
        ({required String path}) => 'parsed:$path',
      );

      final result = await executor.execute(job).run();
      expect(result.isLeft(), isTrue);

      final stored = await queue.getById('bad-1').run();
      expect(
        stored.getOrElse((l) => throw StateError(l.message)).status,
        JobStatus.failed,
      );
    });
    test('two distinct jobs for the same file publish only one Song', () async {
      final library = DriftMusicLibraryRepository(db, _SilentLogger());
      final executor = JobExecutor.forTesting(
        queue,
        _SilentLogger(),
        ({required String path}) async => 'ok',
        library: library,
      );
      await queue.enqueue(pendingJob(id: 'same-a')).run();
      await queue.enqueue(pendingJob(id: 'same-b')).run();
      expect(
        (await executor.processPending(concurrency: 2).run()).getOrElse(
          (_) => -1,
        ),
        2,
      );
      expect((await library.listSongs().run()).getOrElse((_) => []).length, 1);
    });

    test('two executors racing claim execute exactly once', () async {
      final job = pendingJob(id: 'race');
      await queue.enqueue(job).run();
      final entered = Completer<void>(), release = Completer<void>();
      var calls = 0;
      Future<String> probe({required String path}) async {
        calls++;
        entered.complete();
        await release.future;
        return 'ok';
      }

      final one = JobExecutor.forTesting(queue, _SilentLogger(), probe);
      final two = JobExecutor.forTesting(queue, _SilentLogger(), probe);
      final running = one.execute(job).run();
      await entered.future;
      expect((await two.execute(job).run()).isLeft(), isTrue);
      release.complete();
      expect((await running).isRight(), isTrue);
      expect((await two.execute(job).run()).isLeft(), isTrue);
      expect(calls, 1);
    });

    test(
      'pause then immediate resume fences the old attempt and writes one song',
      () async {
        final job = pendingJob(id: 'pause');
        await queue.enqueue(job).run();
        final entered = Completer<void>(), release = Completer<void>();
        var calls = 0;
        final library = DriftMusicLibraryRepository(db, _SilentLogger());
        final executor = JobExecutor.forTesting(queue, _SilentLogger(), ({
          required String path,
        }) async {
          calls++;
          if (calls == 1) {
            entered.complete();
            await release.future;
          }
          return 'ok';
        }, library: library);
        final running = executor.execute(job).run();
        await entered.future;
        expect((await queue.pause(job.id).run()).isRight(), isTrue);
        expect((await queue.resume(job.id).run()).isRight(), isTrue);
        expect((await executor.execute(job).run()).isLeft(), isTrue);
        release.complete();
        expect((await running).isLeft(), isTrue);
        expect(
          (await library.listSongs().run()).getOrElse((_) => []).length,
          0,
        );
        expect((await executor.execute(job).run()).isRight(), isTrue);
        expect(
          (await library.listSongs().run()).getOrElse((_) => []).length,
          1,
        );
        expect(calls, 2);
      },
    );

    test(
      'cancel during actual asynchronous processing blocks completion and publication',
      () async {
        final job = pendingJob(id: 'cancel');
        await queue.enqueue(job).run();
        final entered = Completer<void>(), release = Completer<void>();
        final library = DriftMusicLibraryRepository(db, _SilentLogger());
        final executor = JobExecutor.forTesting(queue, _SilentLogger(), ({
          required String path,
        }) async {
          entered.complete();
          await release.future;
          throw const CorruptionFailure('synthetic delayed error');
        }, library: library);
        final running = executor.execute(job).run();
        await entered.future;
        expect((await queue.cancel(job.id).run()).isRight(), isTrue);
        release.complete();
        expect((await running).isLeft(), isTrue);
        expect(
          (await queue.getById(job.id).run())
              .getOrElse((l) => throw StateError(l.message))
              .status,
          JobStatus.cancelled,
        );
        expect(
          (await library.listSongs().run()).getOrElse((_) => []).length,
          0,
        );
      },
    );
  });

  test(
    'disk restart recovers running, preserves paused and completed, fences physical jobs',
    () async {
      await db.close();
      final dir = await Directory.systemTemp.createTemp('ahangban_restart_');
      final file = File('${dir.path}/jobs.sqlite');
      var disk = AppDatabase.forTesting(NativeDatabase(file));
      try {
        var repo = DriftJobQueueRepository(disk, _SilentLogger());
        for (final job in [
          pendingJob(id: 'running'),
          pendingJob(id: 'paused'),
          pendingJob(id: 'done'),
          pendingJob(id: 'physical', type: JobType.fileQuarantine),
        ]) {
          await repo.enqueue(job).run();
          final run = (await repo.claim(job.id).run()).getOrElse(
            (f) => throw StateError(f.message),
          )!;
          if (job.id == 'paused') await repo.pause(job.id).run();
          if (job.id == 'done') await repo.complete(run).run();
        }
        await disk.close();
        disk = AppDatabase.forTesting(NativeDatabase(file));
        repo = DriftJobQueueRepository(disk, _SilentLogger());
        expect(
          (await repo.recoverInterruptedJobs().run()).getOrElse(
            (f) => throw StateError(f.message),
          ),
          3,
        );
        final pending = (await repo.listRunnableJobs().run()).getOrElse(
          (_) => [],
        );
        expect(pending.map((j) => j.id), ['running']);
        expect(
          (await repo.getById('physical').run())
              .getOrElse((f) => throw StateError(f.message))
              .status,
          JobStatus.pending,
        );
        expect(
          (await repo.getById('paused').run())
              .getOrElse((f) => throw StateError(f.message))
              .status,
          JobStatus.paused,
        );
        expect(
          (await repo.getById('done').run())
              .getOrElse((f) => throw StateError(f.message))
              .status,
          JobStatus.completed,
        );
      } finally {
        await disk.close();
        await dir.delete(recursive: true);
        db = AppDatabase.forTesting(NativeDatabase.memory());
      }
    },
  );
}
