import 'dart:io';

import 'package:app/application/apply_organization_use_case.dart';
import 'package:app/application/preview_organization_use_case.dart';
import 'package:app/core/errors/app_failure.dart';
import 'package:app/core/logging/app_logger.dart';
import 'package:app/data/tags/rust_tag_editor_repository.dart';
import 'package:app/domain/dtos/preview_result.dart';
import 'package:app/domain/dtos/song_naming_context.dart';
import 'package:app/domain/dtos/tag_write_request.dart';
import 'package:app/domain/dtos/undo_payload.dart';
import 'package:app/domain/entities/job.dart';
import 'package:app/domain/entities/song.dart';
import 'package:app/domain/repositories/i_job_queue_repository.dart';
import 'package:app/domain/services/folder_organization_engine.dart';
import 'package:app/domain/services/rename_template_engine.dart';
import 'package:app/src/rust/api/tag_editor.dart';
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

class _FakeJobQueue implements IJobQueueRepository {
  final List<Job> enqueued = [];

  @override
  AppTask<Job> enqueue(Job job) {
    enqueued.add(job);
    return TaskEither.right(job);
  }

  @override
  AppTask<List<Job>> listJobs({
    JobStatus? status,
    int limit = 100,
    int offset = 0,
  }) => TaskEither.right(List.unmodifiable(enqueued));

  @override
  AppTask<Job> getById(String jobId) {
    final found = enqueued.where((j) => j.id == jobId);
    if (found.isEmpty) {
      return TaskEither.left(NotFoundFailure('job not found: $jobId'));
    }
    return TaskEither.right(found.first);
  }

  @override
  Stream<List<Job>> watchJobs({JobStatus? status}) => Stream.value(enqueued);

  @override
  AppTask<Job> pause(String jobId) => getById(jobId);

  @override
  AppTask<Job> resume(String jobId) => getById(jobId);

  @override
  AppTask<Job> cancel(String jobId) => getById(jobId);

  @override
  AppTask<Job> updateProgress(String jobId, double progress) => getById(jobId);

  @override
  AppTask<Job> markCompleted(String jobId) => getById(jobId);

  @override
  AppTask<Job> markFailed(String jobId, String errorMessage) => getById(jobId);
}

Song _song({
  String id = 's1',
  String path = r'C:\lib\raw\track.mp3',
  String title = 'Hello',
  String? artist = 'Artist A',
  String? album = 'Album B',
  int? track = 3,
  int? year = 2020,
  String? genre = 'Rock',
}) {
  return Song(
    id: id,
    filePath: path,
    title: title,
    artistName: artist,
    albumTitle: album,
    trackNumber: track,
    year: year,
    genre: genre,
  );
}

void main() {
  group('RenameTemplateEngine', () {
    const engine = RenameTemplateEngine();

    test('renders %artist% - %title% with extension', () {
      final result = engine.render(
        template: '%artist% - %title%',
        context: SongNamingContext(song: _song(), extension: '.mp3'),
      );
      expect(result.getOrElse((_) => ''), equals('Artist A - Hello.mp3'));
    });

    test('sanitizes reserved characters', () {
      final result = engine.render(
        template: '%title%',
        context: SongNamingContext(
          song: _song(title: r'A<>:"/\|?*B'),
          extension: '.flac',
        ),
      );
      expect(result.getOrElse((_) => ''), equals('A_________B.flac'));
    });

    test('rejects empty template', () {
      final result = engine.render(
        template: '   ',
        context: SongNamingContext(song: _song()),
      );
      expect(result.isLeft(), isTrue);
      expect(result.fold((f) => f, (_) => null), isA<ValidationFailure>());
    });
  });

  group('FolderOrganizationEngine', () {
    test('builds Artist/Album/Track structure', () {
      const engine = FolderOrganizationEngine();
      final result = engine.buildDestinationPath(
        libraryRoot: r'H:\Music',
        context: SongNamingContext(song: _song(), extension: '.mp3'),
      );
      expect(
        result.getOrElse((_) => ''),
        equals(p.join(r'H:\Music', 'Artist A', 'Album B', '03 - Hello.mp3')),
      );
    });
  });

  group('PreviewOrganizationUseCase dry-run', () {
    test('produces PreviewResult without changing paths in-place', () {
      final useCase = PreviewOrganizationUseCase();
      final songs = [_song()];
      final result = useCase(
        songs: songs,
        libraryRoot: r'H:\Music',
        pendingTagWrites: {
          's1': const TagWriteRequest(
            songId: 's1',
            filePath: r'C:\lib\raw\track.mp3',
            title: 'Fixed Title',
          ),
        },
      );

      final preview = result.getOrElse((_) => const PreviewResult(changes: []));
      expect(preview.isDryRun, isTrue);
      expect(preview.changes, hasLength(1));
      expect(preview.changes.first.willChange, isTrue);
      expect(preview.changes.first.willRenameOrMove, isTrue);
      expect(preview.changes.first.tagsChanged, isTrue);
      expect(
        preview.changes.first.proposedPath,
        equals(p.join(r'H:\Music', 'Artist A', 'Album B', '03 - Hello.mp3')),
      );
      // Original song path untouched.
      expect(songs.first.filePath, equals(r'C:\lib\raw\track.mp3'));
    });

    test('rename-only template stays in same directory', () {
      final useCase = PreviewOrganizationUseCase();
      final result = useCase(
        songs: [_song(path: p.join('lib', 'raw', 'track.mp3'))],
        libraryRoot: r'H:\Music',
        renameOnlyTemplate: '%artist% - %title%',
      );
      final preview = result.getOrElse((_) => const PreviewResult(changes: []));
      expect(
        preview.changes.first.proposedPath,
        equals(p.join('lib', 'raw', 'Artist A - Hello.mp3')),
      );
    });
  });

  group('UndoPayload', () {
    test('round-trips through job payload map', () {
      final undo = UndoPayload(
        operation: UndoOperation.move,
        songId: 's1',
        beforePath: r'C:\a\x.mp3',
        afterPath: r'C:\b\y.mp3',
        beforeTagsJson: UndoPayload.tagsToJson({'title': 'Old'}),
        afterTagsJson: UndoPayload.tagsToJson({'title': 'New'}),
      );
      final restored = UndoPayload.tryFromJobPayload(undo.toJobPayload());
      expect(restored, equals(undo));
    });
  });

  group('ApplyOrganizationUseCase undo jobs', () {
    test(
      'refuses mutations when the pre-change snapshot cannot be read',
      () async {
        var mutations = 0;
        final tagEditor = RustTagEditorRepository.forTesting(
          _SilentLogger(),
          readTags: ({required String path}) async =>
              throw FileSystemException('read failed', path),
          writeTags: ({required String path, required AudioTags tags}) async {
            mutations++;
            return path;
          },
          moveFile:
              ({
                required String sourcePath,
                required String destinationPath,
              }) async {
                mutations++;
                return destinationPath;
              },
        );
        final queue = _FakeJobQueue();
        final result =
            await ApplyOrganizationUseCase.forTesting(tagEditor, queue)
                .call(
                  preview: const PreviewResult(
                    changes: [
                      FileChangePreview(
                        songId: 's1',
                        currentPath: '/a.mp3',
                        proposedPath: '/b.mp3',
                      ),
                    ],
                  ),
                )
                .run();
        expect(result.isLeft(), isTrue);
        expect(mutations, 0);
        expect(queue.enqueued, isEmpty);
      },
    );

    test('enqueues undo job for each physical change', () async {
      final calls = <String>[];
      final tagEditor = RustTagEditorRepository.forTesting(
        _SilentLogger(),
        readTags: ({required String path}) async {
          calls.add('read:$path');
          return const AudioTags(title: 'Hello', artist: 'Artist A');
        },
        writeTags: ({required String path, required AudioTags tags}) async {
          calls.add('write:$path:${tags.title}');
          return path;
        },
        moveFile:
            ({
              required String sourcePath,
              required String destinationPath,
            }) async {
              calls.add('move:$sourcePath->$destinationPath');
              return destinationPath;
            },
      );
      final queue = _FakeJobQueue();
      final apply = ApplyOrganizationUseCase.forTesting(tagEditor, queue);

      final preview = PreviewResult(
        changes: [
          FileChangePreview(
            songId: 's1',
            currentPath: r'C:\lib\raw\track.mp3',
            proposedPath: p.join(
              r'H:\Music',
              'Artist A',
              'Album B',
              '03 - Hello.mp3',
            ),
            tagChanges: const TagWriteRequest(
              songId: 's1',
              filePath: r'C:\lib\raw\track.mp3',
              title: 'Fixed',
            ),
          ),
        ],
        isDryRun: true,
      );

      final result = await apply(preview: preview).run();
      expect(result.isRight(), isTrue);
      final applied = result.getOrElse(
        (_) => const ApplyOrganizationResult(appliedCount: 0, undoJobIds: []),
      );
      expect(applied.appliedCount, 1);
      expect(applied.undoJobIds, hasLength(1));
      expect(queue.enqueued, hasLength(1));
      expect(queue.enqueued.first.type, JobType.undo);
      expect(queue.enqueued.first.status, JobStatus.paused);

      final undo = UndoPayload.tryFromJobPayload(queue.enqueued.first.payload);
      expect(undo, isNotNull);
      expect(undo!.operation, UndoOperation.move);
      expect(undo.beforePath, r'C:\lib\raw\track.mp3');
      expect(undo.afterPath, preview.changes.first.proposedPath);
      expect(calls.any((c) => c.startsWith('write:')), isTrue);
      expect(calls.any((c) => c.startsWith('move:')), isTrue);
    });
  });

  group('RustTagEditorRepository error mapping', () {
    test('maps file system style errors to InfrastructureFailure', () async {
      final repo = RustTagEditorRepository.forTesting(
        _SilentLogger(),
        readTags: ({required String path}) async {
          throw FileSystemException('Permission denied', path);
        },
        writeTags: ({required String path, required AudioTags tags}) async =>
            path,
        moveFile:
            ({
              required String sourcePath,
              required String destinationPath,
            }) async => destinationPath,
      );

      final result = await repo.readTags(r'C:\locked.mp3').run();
      expect(result.isLeft(), isTrue);
      expect(result.fold((f) => f, (_) => null), isA<InfrastructureFailure>());
    });
  });
}
