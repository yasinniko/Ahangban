import 'dart:io';

import 'package:app/application/analyze_audio_integrity_use_case.dart';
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
import 'package:app/domain/entities/song.dart';
import 'package:app/domain/repositories/i_tag_editor_repository.dart';
import 'package:app/src/rust/frb_generated.dart';
import 'package:drift/native.dart';
import 'package:flutter_rust_bridge/flutter_rust_bridge_for_generated.dart';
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
  TaskEither<AppFailure, String> moveFile({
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
  TaskEither<AppFailure, Song> readTags(String filePath) {
    return TaskEither.of(Song(id: '1', filePath: filePath, title: 'Fake'));
  }

  @override
  TaskEither<AppFailure, Song> writeTags(TagWriteRequest request) {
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
    late AnalyzeAudioIntegrityUseCase analyzeIntegrity;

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
      analyzeIntegrity = AnalyzeAudioIntegrityUseCase(
        musicLibraryRepo,
        integrityRepo,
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

    Future<bool> initFfiOrSkip() async {
      final libPath = Platform.isWindows
          ? 'rust/target/debug/musesync_audio.dll'
          : 'rust/target/debug/libmusesync_audio.so';

      if (!File(libPath).existsSync()) {
        markTestSkipped('run cargo build in app/rust first ($libPath not found)');
        return false;
      }
      if (!RustLib.instance.initialized) {
        await RustLib.init(externalLibrary: ExternalLibrary.open(libPath));
      }
      return true;
    }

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
      if (!await initFfiOrSkip()) return;

      final trueValidData = [
        0x52, 0x49, 0x46, 0x46, 0x24, 0x00, 0x00, 0x00,
        0x57, 0x41, 0x56, 0x45, 0x66, 0x6D, 0x74, 0x20,
        0x10, 0x00, 0x00, 0x00, 0x01, 0x00, 0x01, 0x00,
        0x44, 0xAC, 0x00, 0x00, 0x88, 0x58, 0x01, 0x00,
        0x02, 0x00, 0x10, 0x00, 0x64, 0x61, 0x74, 0x61,
        0x02, 0x00, 0x00, 0x00, 0x00, 0x00,
      ];

      final file1 = File(p.join(tempDir.path, 'song1.wav'));
      final file2 = File(p.join(tempDir.path, 'song1_copy.wav'));

      file1.writeAsBytesSync(trueValidData);
      file2.writeAsBytesSync(trueValidData); // Exact same content

      final s1 = Song(id: '1', filePath: file1.path, title: 'Song 1');
      final s2 = Song(id: '2', filePath: file2.path, title: 'Song 1 Copy');
      await musicLibraryRepo.upsertSong(s1).run();
      await musicLibraryRepo.upsertSong(s2).run();

      // Analyze using real Rust logic (it will compute hashes based on file payload)
      final a1Result = await analyzeIntegrity(songId: '1', filePath: file1.path).run();
      final a2Result = await analyzeIntegrity(songId: '2', filePath: file2.path).run();
      expect(a1Result.isRight(), isTrue);
      expect(a2Result.isRight(), isTrue);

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
      if (!await initFfiOrSkip()) return;

      final badData = [0x52, 0x49, 0x46, 0x46, 0x10, 0x00, 0x00, 0x00, 0x57, 0x41, 0x56]; // Truncated WAV header
      final badFile = File(p.join(tempDir.path, 'bad.wav'));
      badFile.writeAsBytesSync(badData);

      final s = Song(id: 'c1', filePath: badFile.path, title: 'Bad Song');
      await musicLibraryRepo.upsertSong(s).run();

      // Analyze using real Rust logic (will flag as corrupted)
      final aResult = await analyzeIntegrity(songId: 'c1', filePath: badFile.path).run();
      expect(aResult.isRight(), isTrue);

      final listResult = await integrityRepo.listCorruptedFiles().run();
      expect(listResult.isRight(), true);
      final corruptedFiles = listResult.toOption().toNullable()!;
      expect(corruptedFiles.length, 1);
      expect(corruptedFiles.first.filePath, contains('bad.wav'));

      final delResult = await handleCorrupted.delete(corruptedFiles.first).run();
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
