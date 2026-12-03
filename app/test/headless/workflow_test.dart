import 'dart:io';

import 'package:app/application/apply_organization_use_case.dart';
import 'package:app/application/detect_duplicates_use_case.dart';
import 'package:app/application/handle_corrupted_file_use_case.dart';
import 'package:app/application/preview_organization_use_case.dart';
import 'package:app/application/resolve_duplicates_use_case.dart';
import 'package:app/application/scan_and_enqueue_use_case.dart';
import 'package:app/core/errors/app_failure.dart';
import 'package:app/core/logging/app_logger.dart';
import 'package:app/data/integrity/drift_integrity_repository.dart';
import 'package:app/data/job_queue/drift_job_queue_repository.dart';
import 'package:app/data/library/drift_music_library_repository.dart';
import 'package:app/data/scanner/local_directory_scanner.dart';
import 'package:app/data/settings/drift_settings_repository.dart';
import 'package:app/db/app_database.dart';
import 'package:app/domain/dtos/tag_write_request.dart';
import 'package:app/domain/entities/app_settings.dart';
import 'package:app/domain/entities/corrupted_file_log.dart';
import 'package:app/domain/entities/audio_analysis.dart';
import 'package:app/domain/entities/song.dart';
import 'package:app/domain/repositories/i_tag_editor_repository.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:path/path.dart' as p;

class _SilentLogger extends AppLoggerBase {
  @override
  void debug(String message, {Object? error, StackTrace? stackTrace}) {}
  @override
  void error(String message, {Object? error, StackTrace? stackTrace}) {}
  @override
  void performance(String message, {Duration? duration, Object? error}) {}
}

class _FakeTagEditor implements ITagEditorRepository {
  @override
  AppTask<String> moveFile({
    required String sourcePath,
    required String destinationPath,
  }) {
    return TaskEither(() async {
      final destFile = File(destinationPath);
      await destFile.parent.create(recursive: true);
      await File(sourcePath).copy(destinationPath);
      await File(sourcePath).delete();
      return Right(destinationPath);
    });
  }

  @override
  AppTask<Song> readTags(String filePath) {
    return TaskEither.of(Song(id: '1', filePath: filePath, title: 'Fake'));
  }

  @override
  AppTask<Song> writeTags(TagWriteRequest request) {
    return TaskEither.of(
      Song(
        id: request.songId,
        filePath: request.filePath,
        title: request.title ?? 'Fake',
      ),
    );
  }
}

void main() {
  group('Headless Workflow Verification', () {
    late Directory tempDir;
    late AppDatabase db;
    late _SilentLogger logger;
    late ScanAndEnqueueUseCase scanAndEnqueue;
    late DriftJobQueueRepository jobQueueRepo;
    late DriftMusicLibraryRepository musicLibraryRepo;
    late DriftIntegrityRepository integrityRepo;
    late DetectDuplicatesUseCase detectDuplicates;
    late ResolveDuplicatesUseCase resolveDuplicates;
    late HandleCorruptedFileUseCase handleCorrupted;
    late PreviewOrganizationUseCase previewOrg;
    late ApplyOrganizationUseCase applyOrg;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('ahangban_workflow_');
      db = AppDatabase.forTesting(NativeDatabase.memory());
      logger = _SilentLogger();

      jobQueueRepo = DriftJobQueueRepository(db, logger);
      musicLibraryRepo = DriftMusicLibraryRepository(db, logger);
      integrityRepo = DriftIntegrityRepository(db, logger);
      final settingsRepo = DriftSettingsRepository(db, logger);

      final scanner = LocalDirectoryScanner(logger);
      scanAndEnqueue = ScanAndEnqueueUseCase(scanner, jobQueueRepo, logger);

      detectDuplicates = DetectDuplicatesUseCase.forTesting(
        musicLibraryRepo,
        integrityRepo,
        logger,
      );
      resolveDuplicates = ResolveDuplicatesUseCase.forTesting(
        integrityRepo,
        musicLibraryRepo,
        jobQueueRepo,
        logger,
      );
      handleCorrupted = HandleCorruptedFileUseCase.forTesting(
        integrityRepo,
        jobQueueRepo,
        logger,
      );

      previewOrg = PreviewOrganizationUseCase.forTesting();
      applyOrg = ApplyOrganizationUseCase.forTesting(_FakeTagEditor(), jobQueueRepo);

      await settingsRepo.save(const AppSettings(defaultFileNameTemplate: '%title%')).run();
    });

    tearDown(() async {
      await db.close();
      if (tempDir.existsSync()) {
        tempDir.deleteSync(recursive: true);
      }
    });

    test('Scan and compare count', () async {
      final file1 = File(p.join(tempDir.path, 'song1.wav'));
      final file2 = File(p.join(tempDir.path, 'song1_copy.wav'));
      final file3 = File(p.join(tempDir.path, 'song2.wav'));

      file1.writeAsStringSync('WAV1');
      file2.writeAsStringSync('WAV1');
      file3.writeAsStringSync('WAV2');

      final scanResult = await scanAndEnqueue(tempDir.path).run();
      expect(scanResult.isRight(), true);
      expect(scanResult.toOption().toNullable(), 3);
    });

    test('Find duplicates', () async {
      final file1 = File(p.join(tempDir.path, 'song1.wav'));
      final file2 = File(p.join(tempDir.path, 'song1_copy.wav'));
      final file3 = File(p.join(tempDir.path, 'song2.wav'));

      file1.writeAsStringSync('WAV1');
      file2.writeAsStringSync('WAV1');
      file3.writeAsStringSync('WAV2');

      final s1 = Song(id: '1', filePath: file1.path, title: 'Song 1');
      final s2 = Song(id: '2', filePath: file2.path, title: 'Song 1 Copy');
      final s3 = Song(id: '3', filePath: file3.path, title: 'Song 2');
      await musicLibraryRepo.upsertSong(s1).run();
      await musicLibraryRepo.upsertSong(s2).run();
      await musicLibraryRepo.upsertSong(s3).run();

      final dt = DateTime.now();
      final a1 = AudioAnalysis(songId: '1', audioPayloadSha256: 'hash1', format: 'wav', analyzedAt: dt);
      final a2 = AudioAnalysis(songId: '2', audioPayloadSha256: 'hash1', format: 'wav', analyzedAt: dt);
      final a3 = AudioAnalysis(songId: '3', audioPayloadSha256: 'hash2', format: 'wav', analyzedAt: dt);
      await integrityRepo.upsertAnalysis(a1).run();
      await integrityRepo.upsertAnalysis(a2).run();
      await integrityRepo.upsertAnalysis(a3).run();

      final dupResult = await detectDuplicates().run();
      expect(dupResult.isRight(), true);

      final groupsResult = await integrityRepo.listDuplicateGroups().run();
      final groupList = groupsResult.toOption().toNullable();
      expect(groupList, isNotNull);
      expect(groupList!.length, 1);
      expect(groupList.first.members.length, 2);

      final resolveResult = await resolveDuplicates.resolveGroup(
        group: groupList.first,
        keepSongId: '1',
      ).run();
      expect(resolveResult.isRight(), true);
      expect(resolveResult.toOption().toNullable(), 1);
    });

    test('Corrupted file logging', () async {
      final log = CorruptedFileLog(
        id: 'c1',
        filePath: p.join(tempDir.path, 'bad.wav'),
        detectedAt: DateTime.now(),
        reasons: ['broken_wav_header'],
      );

      await integrityRepo.logCorruption(log).run();

      final listResult = await integrityRepo.listCorruptedFiles().run();
      expect(listResult.isRight(), true);
      expect(listResult.toOption().toNullable()!.length, 1);

      final delResult = await handleCorrupted.delete(log).run();
      expect(delResult.isRight(), true);
    });

    test('Preview and Apply organization', () async {
      final file = File(p.join(tempDir.path, 'song_old.wav'));
      file.writeAsStringSync('WAV');

      final s = Song(id: 'org1', filePath: file.path, title: 'New Title');
      await musicLibraryRepo.upsertSong(s).run();

      final previewResult = previewOrg(
        libraryRoot: tempDir.path,
        songs: [s],
        fileNameTemplate: '%title%',
      );

      expect(previewResult.isRight(), true);
      final preview = previewResult.toOption().toNullable()!;
      expect(preview.changes.length, 1);

      final destPath = preview.changes.first.proposedPath;
      expect(destPath, contains('New Title.wav'));
      expect(preview.changes.first.willRenameOrMove, isTrue);

      final applyResult = await applyOrg(preview: preview).run();
      expect(applyResult.isRight(), true);

      final newFile = File(destPath);
      expect(newFile.existsSync(), true);
      expect(file.existsSync(), false);
      expect(applyResult.toOption().toNullable()!.undoJobIds.length, 1);
    });

    test('Mock Network/Dio testing requires production changes', () {
    }, skip: 'Requires modifying MetadataCleaningService to accept Dio injection');
  });
}
