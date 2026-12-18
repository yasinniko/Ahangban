import 'dart:io';

import 'package:app/application/scan_and_enqueue_use_case.dart';
import 'package:app/core/logging/app_logger.dart';
import 'package:app/data/job_queue/drift_job_queue_repository.dart';
import 'package:app/data/job_queue/job_executor.dart';
import 'package:app/data/library/drift_music_library_repository.dart';
import 'package:app/data/library/drift_scan_evidence_repository.dart';
import 'package:app/data/scanner/local_directory_scanner.dart';
import 'package:app/db/app_database.dart';
import 'package:app/domain/entities/song.dart';
import 'package:app/domain/repositories/scan_evidence_repository.dart';
import 'package:drift/drift.dart' show InsertMode;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

class _Logger extends AppLoggerBase {
  @override
  void debug(String message, {Object? error, StackTrace? stackTrace}) {}
  @override
  void error(String message, {Object? error, StackTrace? stackTrace}) {}
  @override
  void performance(String message, {Duration? duration, Object? error}) {}
}

void main() {
  test('successful parse supplies evidence for the next scan', () async {
    final dir = await Directory.systemTemp.createTemp('scan-parse-');
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(() async {
      await db.close();
      await dir.delete(recursive: true);
    });
    final logger = _Logger();
    final library = DriftMusicLibraryRepository(db, logger);
    final evidence = DriftScanEvidenceRepository(db);
    final queue = DriftJobQueueRepository(db, logger);
    final scan = ScanAndEnqueueUseCase(
      LocalDirectoryScanner(logger),
      queue,
      logger,
      evidence,
    );
    final executor = JobExecutor.forTesting(
      queue,
      logger,
      ({required String path}) async => 'probe',
      library: library,
      scanEvidence: evidence,
    );
    final file = await File(p.join(dir.path, 'song.mp3')).writeAsString('audio');
    expect(
      (await scan(
        dir.path,
      ).run()).getOrElse((f) => throw StateError(f.message)),
      1,
    );
    expect(
      (await executor.processPending().run()).getOrElse(
        (f) => throw StateError(f.message),
      ),
      1,
    );
    expect(
      (await scan(
        dir.path,
      ).run()).getOrElse((f) => throw StateError(f.message)),
      0,
    );
    expect(
      (await scan(dir.path, force: true).run())
          .getOrElse((f) => throw StateError(f.message)),
      1,
    );
    expect(
      (await executor.processPending().run())
          .getOrElse((f) => throw StateError(f.message)),
      1,
    );
    final original = (await library.findSongByFilePath(file.path).run())
        .getOrElse((f) => throw StateError(f.message))!;
    await library.upsertSong(original.copyWith(durationMs: 123, acousticFingerprintId: 'old')).run();
    await file.writeAsString('changed audio content');
    expect(
      (await scan(
        dir.path,
      ).run()).getOrElse((f) => throw StateError(f.message)),
      1,
    );
    expect((await executor.processPending().run()).getOrElse((f) => throw StateError(f.message)), 1);
    final updated = (await library.findSongByFilePath(file.path).run())
        .getOrElse((f) => throw StateError(f.message))!;
    expect(updated.durationMs, isNull);
    expect(updated.acousticFingerprintId, isNull);
    await db
        .into(db.appMetas)
        .insert(
          AppMetasCompanion.insert(
            key: 'scan-stat-v1:${file.path}',
            value: 'invalid json',
          ),
          mode: InsertMode.insertOrReplace,
        );
    final invalid = await evidence.readScanEvidence(file.path).run();
    expect(invalid.getOrElse((f) => throw StateError(f.message)), isNull);
  });

  test('only successfully indexed unchanged files are skipped', () async {
    final dir = await Directory.systemTemp.createTemp('scan-evidence-');
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(() async {
      await db.close();
      await dir.delete(recursive: true);
    });
    final logger = _Logger();
    final library = DriftMusicLibraryRepository(db, logger);
    final evidence = DriftScanEvidenceRepository(db);
    final queue = DriftJobQueueRepository(db, logger);
    final scan = ScanAndEnqueueUseCase(
      LocalDirectoryScanner(logger),
      queue,
      logger,
      evidence,
    );
    final stable = await File(p.join(dir.path, 'stable.mp3')).writeAsString('stable');
    final changed = await File(p.join(dir.path, 'changed.mp3')).writeAsString('old');
    final legacy = await File(p.join(dir.path, 'legacy.mp3')).writeAsString('legacy');
    final stale = await File(p.join(dir.path, 'stale.mp3')).writeAsString('stale');
    for (final file in [stable, changed, legacy]) {
      final result = await library
          .upsertSong(
            Song(
              id: file.path,
              filePath: file.path,
              title: 'song',
              lastScannedAt: DateTime.now(),
            ),
          )
          .run();
      result.match((f) => throw StateError(f.message), (_) {});
    }
    for (final file in [stable, changed, stale]) {
      final stamp = (await ScanFileStamp.read(file.path))!;
      final result = await evidence
          .writeScanEvidence(file.path, file.path, stamp)
          .run();
      result.match((f) => throw StateError(f.message), (_) {});
    }
    await changed.writeAsString('new content with different size');
    final result = await scan(dir.path).run();
    expect(result.getOrElse((f) => throw StateError(f.message)), 3);
    await stable.delete();
    final again = await scan(dir.path).run();
    expect(again.getOrElse((f) => throw StateError(f.message)), 3);
    final preserved = await library.findSongByFilePath(stable.path).run();
    expect(preserved.getOrElse((f) => throw StateError(f.message)), isNotNull);
  });
}
