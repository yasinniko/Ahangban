import 'package:app/core/errors/app_failure.dart';
import 'package:app/core/logging/app_logger.dart';
import 'package:app/data/job_queue/drift_job_queue_repository.dart';
import 'package:app/data/job_queue/job_executor.dart';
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

      // pending -> running via progress
      final running = await queue.updateProgress(job.id, 0.2).run();
      expect(
        running.getOrElse((l) => throw StateError(l.message)).status,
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
        JobStatus.running,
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

    test('cancelled jobs remain cancelled after late worker updates', () async {
      await queue.enqueue(pendingJob(id: 'cancel-late')).run();
      await queue.cancel('cancel-late').run();
      final results = await Future.wait([
        queue.markFailed('cancel-late', 'cancelled').run(),
        queue.markCompleted('cancel-late').run(),
        queue.updateProgress('cancel-late', 0.9).run(),
      ]);
      expect(results.last.isLeft(), isTrue);
      final current = await queue.getById('cancel-late').run();
      expect(current.getRight().toNullable()!.status, JobStatus.cancelled);
    });

    test('markCompleted and markFailed', () async {
      await queue.enqueue(pendingJob(id: 'c1')).run();
      await queue.updateProgress('c1', 0.5).run();
      final done = await queue.markCompleted('c1').run();
      expect(
        done.getOrElse((l) => throw StateError(l.message)).status,
        JobStatus.completed,
      );

      await queue.enqueue(pendingJob(id: 'f1')).run();
      final failed = await queue.markFailed('f1', 'boom').run();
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
      }) async {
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
        ({required String path}) async => 'parsed:$path',
      );

      final result = await executor.execute(job).run();
      expect(result.isLeft(), isTrue);

      final stored = await queue.getById('bad-1').run();
      expect(
        stored.getOrElse((l) => throw StateError(l.message)).status,
        JobStatus.failed,
      );
    });
  });
}
