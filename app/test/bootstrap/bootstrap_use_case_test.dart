import 'dart:io';

import 'package:app/bootstrap/bootstrap.dart';
import 'package:app/core/logging/app_logger.dart';
import 'package:app/data/job_queue/drift_job_queue_repository.dart';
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
  final logger = _SilentLogger();

  Job makeJob(String id) => Job(
    id: id,
    type: JobType.audioParse,
    status: JobStatus.pending,
    createdAt: DateTime.utc(2026),
  );

  BootstrapUseCase bootstrap(
    AppDatabase db, {
    bool locked = true,
    String Function({required String path})? probe,
  }) => BootstrapUseCase.forTesting(
    logger,
    db,
    DriftJobQueueRepository(db, logger),
    holdsProcessLock: () => locked,
    probe: probe ?? ({required String path}) => 'synthetic:$path',
  );

  test(
    'reproduces old default-id upsert error on existing phase key',
    () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      try {
        await db
            .into(db.appMetas)
            .insert(AppMetasCompanion.insert(key: 'phase', value: '9'));
        // Exact API used by fcd21e0: defaults to primary id, not unique key.
        await expectLater(
          db
              .into(db.appMetas)
              .insertOnConflictUpdate(
                AppMetasCompanion.insert(key: 'phase', value: '1'),
              ),
          throwsA(
            isA<SqliteException>().having(
              (e) => e.extendedResultCode,
              'SQLite UNIQUE constraint code',
              2067,
            ),
          ),
        );
      } finally {
        await db.close();
      }
    },
  );

  test(
    'fresh database bootstrap twice creates one stable phase marker',
    () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      try {
        final useCase = bootstrap(db);
        expect((await useCase()).isRight(), isTrue);
        final original = await db.select(db.appMetas).getSingle();
        expect(original.key, 'phase');
        expect(original.value, '1');
        expect((await useCase()).isRight(), isTrue);
        expect(await db.select(db.appMetas).getSingle(), original);
      } finally {
        await db.close();
      }
    },
  );

  test(
    'two disk startups preserve existing phase, settings, rows, and queue recovery',
    () async {
      final dir = await Directory.systemTemp.createTemp('ahangban_boot_test_');
      final file = File('${dir.path}/synthetic.sqlite');
      try {
        Map<String, AppMeta> original = {};
        final seeded = AppDatabase.forTesting(NativeDatabase(file));
        try {
          await seeded
              .into(seeded.appMetas)
              .insert(AppMetasCompanion.insert(key: 'phase', value: '9'));
          await seeded
              .into(seeded.appMetas)
              .insert(
                AppMetasCompanion.insert(
                  key: 'settings.themeMode',
                  value: 'dark',
                ),
              );
          await seeded
              .into(seeded.appMetas)
              .insert(
                AppMetasCompanion.insert(
                  key: 'synthetic.unrelated',
                  value: 'preserved',
                ),
              );
          original = {
            for (final row in await seeded.select(seeded.appMetas).get())
              row.key: row,
          };
          final queue = DriftJobQueueRepository(seeded, logger);
          for (final id in ['running', 'paused', 'completed', 'cancelled']) {
            expect((await queue.enqueue(makeJob(id)).run()).isRight(), isTrue);
            final attempt = (await queue.claim(id).run()).getOrElse(
              (failure) => throw StateError(failure.message),
            )!;
            if (id == 'paused') {
              expect((await queue.pause(id).run()).isRight(), isTrue);
            }
            if (id == 'completed') {
              expect((await queue.complete(attempt).run()).isRight(), isTrue);
            }
            if (id == 'cancelled') {
              expect((await queue.cancel(id).run()).isRight(), isTrue);
            }
          }
        } finally {
          await seeded.close();
        }
        for (var startup = 0; startup < 2; startup++) {
          final db = AppDatabase.forTesting(NativeDatabase(file));
          try {
            var probes = 0;
            expect(
              (await bootstrap(
                db,
                probe: ({required String path}) {
                  expect(path, 'phase1-probe');
                  probes++;
                  return 'synthetic';
                },
              )()).isRight(),
              isTrue,
            );
            expect(probes, 1);
            expect({
              for (final row in await db.select(db.appMetas).get())
                row.key: row,
            }, original);
            final jobs = {
              for (final row in await db.select(db.jobRecords).get())
                row.id: row,
            };
            expect(jobs.length, 4);
            expect(jobs['running']!.status, 'pending');
            expect(jobs['paused']!.status, 'paused');
            expect(jobs['completed']!.status, 'completed');
            expect(jobs['cancelled']!.status, 'cancelled');
            expect(jobs.values.every((row) => row.leaseToken == null), isTrue);
          } finally {
            await db.close();
          }
        }
      } finally {
        await dir.delete(recursive: true);
      }
    },
  );

  test(
    'missing process lock rejects bootstrap before any writes, recovery or probe',
    () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      try {
        final queue = DriftJobQueueRepository(db, logger);
        await queue.enqueue(makeJob('running')).run();
        final attempt = (await queue.claim('running').run()).getOrElse(
          (failure) => throw StateError(failure.message),
        )!;
        var probes = 0;
        final result = await bootstrap(
          db,
          locked: false,
          probe: ({required String path}) {
            probes++;
            return 'must not execute';
          },
        )();
        expect(result.isLeft(), isTrue);
        expect(probes, 0);
        expect(await db.select(db.appMetas).get(), isEmpty);
        final row = await db.select(db.jobRecords).getSingle();
        expect(row.status, 'running');
        expect(row.leaseToken, attempt.token);
      } finally {
        await db.close();
      }
    },
  );
}
