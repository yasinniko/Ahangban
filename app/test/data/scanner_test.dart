import 'dart:io';

import 'package:app/core/logging/app_logger.dart';
import 'package:app/data/job_queue/drift_job_queue_repository.dart';
import 'package:app/data/imports/drift_import_repository.dart';
import 'package:app/data/scanner/local_directory_scanner.dart';
import 'package:app/data/scanner/supported_audio_formats.dart';
import 'package:app/application/scan_and_enqueue_use_case.dart';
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
  group('SupportedAudioFormats', () {
    test('accepts common audio extensions case-insensitively', () {
      expect(SupportedAudioFormats.isSupported(r'C:\a\Song.MP3'), isTrue);
      expect(SupportedAudioFormats.isSupported('/tmp/x.flac'), isTrue);
      expect(SupportedAudioFormats.isSupported('/tmp/x.txt'), isFalse);
    });
  });

  group('LocalDirectoryScanner', () {
    late Directory tempDir;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('musesync_scan_');
      await File('${tempDir.path}/a.mp3').writeAsString('x');
      await File('${tempDir.path}/notes.txt').writeAsString('nope');
      final nested = Directory('${tempDir.path}/nested')..createSync();
      await File('${nested.path}/b.flac').writeAsString('y');
      await File('${nested.path}/c.wav').writeAsString('z');
    });

    tearDown(() async {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    test('streams only supported audio files recursively', () async {
      final scanner = LocalDirectoryScanner(_SilentLogger());
      final paths = <String>[];

      await for (final file in scanner.scan(tempDir.path)) {
        paths.add(file.path);
      }

      expect(paths.length, 3);
      expect(paths.any((p) => p.endsWith('a.mp3')), isTrue);
      expect(paths.any((p) => p.endsWith('b.flac')), isTrue);
      expect(paths.any((p) => p.endsWith('c.wav')), isTrue);
      expect(paths.any((p) => p.endsWith('notes.txt')), isFalse);
    });
  });

  group('ScanAndEnqueueUseCase', () {
    late Directory tempDir;
    late AppDatabase db;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('musesync_enqueue_');
      await File('${tempDir.path}/one.mp3').writeAsString('1');
      await File('${tempDir.path}/two.ogg').writeAsString('2');
      db = AppDatabase.forTesting(NativeDatabase.memory());
    });

    tearDown(() async {
      await db.close();
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    test('enqueues one audioParse job per streamed file', () async {
      final logger = _SilentLogger();
      final queue = DriftJobQueueRepository(db, logger);
      final useCase = ScanAndEnqueueUseCase(
        LocalDirectoryScanner(logger),
        DriftImportRepository(db),
        logger,
      );

      final result = await useCase(tempDir.path).run();
      expect(result.getOrElse((l) => throw StateError(l.message)), 2);

      final jobs = await queue.listJobs().run();
      final list = jobs.getOrElse((l) => throw StateError(l.message));
      expect(list.length, 2);
      expect(list.every((j) => j.type == JobType.audioParse), isTrue);
      expect(list.every((j) => j.status == JobStatus.pending), isTrue);
      expect(list.every((j) => j.payload.containsKey('filePath')), isTrue);
    });
  });
}
