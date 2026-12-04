import 'dart:io';

import 'package:app/core/logging/app_logger.dart';
import 'package:app/data/job_queue/drift_job_queue_repository.dart';
import 'package:app/data/job_queue/job_executor.dart';
import 'package:app/data/library/drift_music_library_repository.dart';
import 'package:app/data/tags/rust_tag_editor_repository.dart';
import 'package:app/db/app_database.dart';
import 'package:app/domain/entities/job.dart';
import 'package:app/src/rust/api/tag_editor.dart';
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

void main() {
  group('Tag Reading in Scan Job Tests', () {
    late Directory tempDir;
    late AppDatabase db;
    late _SilentLogger logger;
    late DriftJobQueueRepository jobQueueRepo;
    late DriftMusicLibraryRepository musicLibraryRepo;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('ahangban_tag_scan_');
      db = AppDatabase.forTesting(NativeDatabase.memory());
      logger = _SilentLogger();

      jobQueueRepo = DriftJobQueueRepository(db, logger);
      musicLibraryRepo = DriftMusicLibraryRepository(db, logger);
    });

    tearDown(() async {
      await db.close();
      if (tempDir.existsSync()) {
        tempDir.deleteSync(recursive: true);
      }
    });

    test('AudioParse job populates Song from valid ID3 tags', () async {
      final mp3File = File(p.join(tempDir.path, '01. Sample - Track.mp3'))
        ..writeAsStringSync('DUMMY_MP3');

      final tagEditor = RustTagEditorRepository.forTesting(
        logger,
        readTags: ({required String path}) async => const AudioTags(
          title: 'Real Song Title',
          artist: 'Real Artist Name',
          album: 'Real Album Title',
          year: 2024,
          track: 1,
        ),
        writeTags: ({required String path, required AudioTags tags}) async =>
            path,
        moveFile:
            ({
              required String sourcePath,
              required String destinationPath,
            }) async => destinationPath,
      );

      final executor = JobExecutor.forTesting(
        jobQueueRepo,
        logger,
        ({required path}) async => 'probe_ok',
        library: musicLibraryRepo,
        tagEditor: tagEditor,
      );

      final job = Job(
        id: 'job_valid_tags',
        type: JobType.audioParse,
        status: JobStatus.pending,
        createdAt: DateTime.now(),
        payload: {'filePath': mp3File.path},
      );
      await jobQueueRepo.enqueue(job).run();

      await executor.execute(job).run();

      final songResult = await musicLibraryRepo
          .findSongByFilePath(mp3File.path)
          .run();
      final song = songResult.toOption().toNullable()!;

      expect(song.title, 'Real Song Title');
      expect(song.artistName, 'Real Artist Name');
      expect(song.albumTitle, 'Real Album Title');
      expect(song.year, 2024);
      expect(song.trackNumber, 1);
    });

    test(
      'AudioParse job falls back to filename when tags are missing or empty',
      () async {
        final mp3File = File(
          p.join(tempDir.path, 'Ehsan Daryadel - Khodet.mp3'),
        )..writeAsStringSync('DUMMY_MP3');

        final tagEditor = RustTagEditorRepository.forTesting(
          logger,
          readTags: ({required String path}) async => const AudioTags(),
          writeTags: ({required String path, required AudioTags tags}) async =>
              path,
          moveFile:
              ({
                required String sourcePath,
                required String destinationPath,
              }) async => destinationPath,
        );

        final executor = JobExecutor.forTesting(
          jobQueueRepo,
          logger,
          ({required path}) async => 'probe_ok',
          library: musicLibraryRepo,
          tagEditor: tagEditor,
        );

        final job = Job(
          id: 'job_no_tags',
          type: JobType.audioParse,
          status: JobStatus.pending,
          createdAt: DateTime.now(),
          payload: {'filePath': mp3File.path},
        );
        await jobQueueRepo.enqueue(job).run();

        await executor.execute(job).run();

        final songResult = await musicLibraryRepo
            .findSongByFilePath(mp3File.path)
            .run();
        final song = songResult.toOption().toNullable()!;

        expect(song.title, 'Khodet');
        expect(song.artistName, 'Ehsan Daryadel');
      },
    );

    test(
      'AudioParse job falls back to filename when tags are suspicious/mojibake',
      () async {
        final mp3File = File(
          p.join(tempDir.path, '02. Evan Band - Alijenab.mp3'),
        )..writeAsStringSync('DUMMY_MP3');

        final tagEditor = RustTagEditorRepository.forTesting(
          logger,
          readTags: ({required String path}) async => const AudioTags(
            title: 'bloghaa.com @iromusic 320',
            artist: 'www.upmusic.com',
          ),
          writeTags: ({required String path, required AudioTags tags}) async =>
              path,
          moveFile:
              ({
                required String sourcePath,
                required String destinationPath,
              }) async => destinationPath,
        );

        final executor = JobExecutor.forTesting(
          jobQueueRepo,
          logger,
          ({required path}) async => 'probe_ok',
          library: musicLibraryRepo,
          tagEditor: tagEditor,
        );

        final job = Job(
          id: 'job_mojibake_tags',
          type: JobType.audioParse,
          status: JobStatus.pending,
          createdAt: DateTime.now(),
          payload: {'filePath': mp3File.path},
        );
        await jobQueueRepo.enqueue(job).run();

        await executor.execute(job).run();

        final songResult = await musicLibraryRepo
            .findSongByFilePath(mp3File.path)
            .run();
        final song = songResult.toOption().toNullable()!;

        expect(song.title, 'Alijenab');
        expect(song.artistName, 'Evan Band');
      },
    );

    test(
      'AudioParse job falls back to filename for ad domain tags (bloghaa.com/upmusic.com)',
      () async {
        final mp3File = File(
          p.join(tempDir.path, 'Reza Sadeghi - Hichi Yani.mp3'),
        )..writeAsStringSync('DUMMY_MP3');

        final tagEditor = RustTagEditorRepository.forTesting(
          logger,
          readTags: ({required String path}) async => const AudioTags(
            title: 'today.bloghaa.com [128]',
            artist: 'mahanmusic.net',
            album: 'Iromusic',
          ),
          writeTags: ({required String path, required AudioTags tags}) async =>
              path,
          moveFile:
              ({
                required String sourcePath,
                required String destinationPath,
              }) async => destinationPath,
        );

        final executor = JobExecutor.forTesting(
          jobQueueRepo,
          logger,
          ({required path}) async => 'probe_ok',
          library: musicLibraryRepo,
          tagEditor: tagEditor,
        );

        final job = Job(
          id: 'job_ad_domain_tags',
          type: JobType.audioParse,
          status: JobStatus.pending,
          createdAt: DateTime.now(),
          payload: {'filePath': mp3File.path},
        );
        await jobQueueRepo.enqueue(job).run();

        await executor.execute(job).run();

        final songResult = await musicLibraryRepo
            .findSongByFilePath(mp3File.path)
            .run();
        final song = songResult.toOption().toNullable()!;

        expect(song.title, 'Hichi Yani');
        expect(song.artistName, 'Reza Sadeghi');
        expect(song.albumTitle, isNull);
      },
    );
  });
}
