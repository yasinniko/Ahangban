import 'package:app/core/errors/app_failure.dart';
import 'package:app/domain/dtos/preview_result.dart';
import 'package:app/domain/dtos/tag_write_request.dart';
import 'package:app/domain/dtos/undo_payload.dart';
import 'package:app/domain/entities/job.dart';
import 'package:app/domain/entities/song.dart';
import 'package:app/domain/repositories/i_job_queue_repository.dart';
import 'package:app/domain/repositories/i_tag_editor_repository.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'package:uuid/uuid.dart';

/// Applies tag writes / moves from a dry-run [PreviewResult] and enqueues undo jobs.
@injectable
class ApplyOrganizationUseCase {
  ApplyOrganizationUseCase(this._tagEditor, this._jobQueue)
    : _uuid = const Uuid();

  ApplyOrganizationUseCase.forTesting(
    this._tagEditor,
    this._jobQueue, {
    Uuid? uuid,
  }) : _uuid = uuid ?? const Uuid();

  final ITagEditorRepository _tagEditor;
  final IJobQueueRepository _jobQueue;
  final Uuid _uuid;

  AppTask<ApplyOrganizationResult> call({required PreviewResult preview}) {
    return TaskEither(() async {
      final undoJobIds = <String>[];
      var applied = 0;

      for (final change in preview.changes) {
        if (!change.willChange) {
          continue;
        }

        final beforeRead = await _tagEditor.readTags(change.currentPath).run();
        final beforeFailure = beforeRead.fold<AppFailure?>(
          (f) => f,
          (_) => null,
        );
        if (beforeFailure != null) {
          return Left(beforeFailure);
        }
        final beforeSong = beforeRead.getOrElse(
          (f) => throw StateError(f.message),
        );
        final tags = change.tagChanges;
        if (tags != null &&
            (tags.filePath != change.currentPath ||
                tags.songId != change.songId)) {
          return const Left(
            ValidationFailure('Tag request does not match preview'),
          );
        }

        TagWriteRequest? writtenTags;
        if (change.tagChanges != null) {
          final writeResult = await _tagEditor
              .writeTags(change.tagChanges!)
              .run();
          final writeFailure = writeResult.fold((f) => f, (_) => null);
          if (writeFailure != null) {
            return Left(writeFailure);
          }
          writtenTags = change.tagChanges;
        }

        var afterPath = change.currentPath;
        if (change.willRenameOrMove) {
          final moveResult = await _tagEditor
              .moveFile(
                sourcePath: change.currentPath,
                destinationPath: change.proposedPath,
              )
              .run();
          final moveFailure = moveResult.fold((f) => f, (_) => null);
          if (moveFailure != null) {
            return Left(moveFailure);
          }
          afterPath = change.proposedPath;
        }

        final operation = _resolveOperation(
          pathChanged: change.willRenameOrMove,
          currentPath: change.currentPath,
          proposedPath: change.proposedPath,
        );

        final undo = UndoPayload(
          operation: operation,
          songId: change.songId,
          beforePath: change.currentPath,
          afterPath: afterPath,
          beforeTagsJson: UndoPayload.tagsToJson(_songTagsMap(beforeSong)),
          afterTagsJson: UndoPayload.tagsToJson(
            writtenTags == null
                ? _songTagsMap(beforeSong)
                : _requestTagsMap(writtenTags),
          ),
        );

        final job = Job(
          id: _uuid.v4(),
          type: JobType.undo,
          // Paused until the user explicitly triggers Undo in the Operations UI.
          status: JobStatus.paused,
          createdAt: DateTime.now().toUtc(),
          payload: undo.toJobPayload(),
        );
        final enqueue = await _jobQueue.enqueue(job).run();
        final enqueueFailure = enqueue.fold((f) => f, (_) => null);
        if (enqueueFailure != null) {
          return Left(enqueueFailure);
        }
        undoJobIds.add(job.id);
        applied++;
      }

      return Right(
        ApplyOrganizationResult(appliedCount: applied, undoJobIds: undoJobIds),
      );
    });
  }

  UndoOperation _resolveOperation({
    required bool pathChanged,
    required String currentPath,
    required String proposedPath,
  }) {
    if (!pathChanged) {
      return UndoOperation.tagWrite;
    }
    // Same parent directory ⇒ rename; otherwise move. Tag snapshots live in JSON.
    final currentDir = currentPath.replaceAll('\\', '/');
    final proposedDir = proposedPath.replaceAll('\\', '/');
    final currentParent = currentDir.contains('/')
        ? currentDir.substring(0, currentDir.lastIndexOf('/'))
        : '';
    final proposedParent = proposedDir.contains('/')
        ? proposedDir.substring(0, proposedDir.lastIndexOf('/'))
        : '';
    if (currentParent == proposedParent) {
      return UndoOperation.rename;
    }
    return UndoOperation.move;
  }

  Map<String, String?> _songTagsMap(Song? song) {
    if (song == null) {
      return const {};
    }
    return {
      'title': song.title,
      'artistName': song.artistName,
      'albumTitle': song.albumTitle,
      'year': song.year?.toString(),
      'trackNumber': song.trackNumber?.toString(),
      'genre': song.genre,
    };
  }

  Map<String, String?> _requestTagsMap(TagWriteRequest request) {
    return {
      'title': request.title,
      'artistName': request.artistName,
      'albumTitle': request.albumTitle,
      'year': request.year?.toString(),
      'trackNumber': request.trackNumber?.toString(),
      'genre': request.genre,
    };
  }
}

class ApplyOrganizationResult {
  const ApplyOrganizationResult({
    required this.appliedCount,
    required this.undoJobIds,
  });

  final int appliedCount;
  final List<String> undoJobIds;
}
