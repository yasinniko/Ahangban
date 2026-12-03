import 'dart:io';

import 'package:app/application/scan_and_enqueue_use_case.dart';
import 'package:app/core/logging/app_logger.dart';
import 'package:app/data/job_queue/drift_job_queue_repository.dart';
import 'package:app/data/scanner/local_directory_scanner.dart';
import 'package:app/db/app_database.dart';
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
  group('Headless Workflow Verification', () {
    late Directory tempDir;
    late AppDatabase db;
    late _SilentLogger logger;
    late ScanAndEnqueueUseCase scanAndEnqueue;
    late DriftJobQueueRepository jobQueueRepo;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('ahangban_workflow_');
      db = AppDatabase.forTesting(NativeDatabase.memory());
      logger = _SilentLogger();

      jobQueueRepo = DriftJobQueueRepository(db, logger);
      final scanner = LocalDirectoryScanner(logger);
      scanAndEnqueue = ScanAndEnqueueUseCase(scanner, jobQueueRepo, logger);
    });

    tearDown(() async {
      await db.close();
      if (tempDir.existsSync()) {
        tempDir.deleteSync(recursive: true);
      }
    });

    test('Scan and compare count', () async {
      final file1 = File('${tempDir.path}/song1.wav');
      final file2 = File('${tempDir.path}/song1_copy.wav');
      final file3 = File('${tempDir.path}/song2.wav');

      file1.writeAsStringSync('WAV1');
      file2.writeAsStringSync('WAV1');
      file3.writeAsStringSync('WAV2');

      final scanResult = await scanAndEnqueue(tempDir.path).run();
      expect(scanResult.isRight(), true);
      expect(scanResult.toOption().toNullable(), 3);
    });

    test(
      'Find duplicates',
      () {},
      skip:
          'Requires adding .forTesting to ResolveDuplicatesUseCase and complex AudioAnalysis injection',
    );

    test(
      'Corrupted file logging',
      () {},
      skip:
          'Requires mocking IIntegrityRepository in HandleCorruptedFileUseCase',
    );

    test(
      'Preview and Apply organization',
      () {},
      skip: 'Requires mocked ITagEditorRepository to test file movement',
    );
  });
}
