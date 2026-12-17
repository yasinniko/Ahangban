import 'package:app/application/organization_destination_check.dart';
import 'package:app/core/errors/app_failure.dart';
import 'package:app/data/job_queue/file_operation_journal.dart';
import 'package:app/domain/dtos/managed_tags.dart';
import 'package:app/domain/dtos/preview_result.dart';
import 'package:app/domain/dtos/undo_payload.dart';
import 'package:app/domain/entities/job.dart';
import 'package:app/domain/entities/song.dart';
import 'package:app/domain/repositories/i_job_queue_repository.dart';
import 'package:app/domain/repositories/i_music_library_repository.dart';
import 'package:app/domain/repositories/i_tag_editor_repository.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'package:uuid/uuid.dart';

/// Applies tag writes / moves from a dry-run [PreviewResult] and enqueues undo jobs.
@injectable
class ApplyOrganizationUseCase {
  ApplyOrganizationUseCase(
    this._tagEditor,
    this._jobQueue,
    this._library,
    this._journal,
  ) : _uuid = const Uuid();

  ApplyOrganizationUseCase.forTesting(
    this._tagEditor,
    this._jobQueue, {
    this._library,
    this._journal,
    Uuid? uuid,
  }) : _uuid = uuid ?? const Uuid();

  final ITagEditorRepository _tagEditor;
  final IJobQueueRepository _jobQueue;
  final IMusicLibraryRepository? _library;
  final FileOperationJournal? _journal;
  final Uuid _uuid;

  AppTask<ApplyOrganizationResult> call({required PreviewResult preview}) {
    return TaskEither(() async {
      final conflict = checkOrganizationDestinations(preview.changes);
      if (conflict != null) return Left(conflict);

      final undoJobIds = <String>[];
      var applied = 0;

      for (final change in preview.changes) {
        if (!change.willChange) {
          continue;
        }

        final library = _library;
        Song? indexed;
        if (library != null) {
          final lookup = await library.getSongById(change.songId).run();
          final failure = lookup.fold<AppFailure?>((f) => f, (_) => null);
          if (failure != null) return Left(failure);
          indexed = lookup.fold((_) => null, (song) => song);
          if (indexed?.filePath != change.currentPath) {
            return const Left(
              ConflictFailure('Library path changed since preview'),
            );
          }
        }

        if (change.tagChanges != null &&
            change.willRenameOrMove &&
            !change.currentPath.toLowerCase().endsWith('.mp3')) {
          return const Left(
            ValidationFailure(
              'Moving files with sidecar tag edits is currently unsupported',
            ),
          );
        }

        final beforeRead =
            await (change.tagChanges == null
                    ? _tagEditor
                          .readTags(change.currentPath)
                          .map(ManagedTags.fromSong)
                    : _tagEditor.readTagSnapshot(change.currentPath))
                .run();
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

        final operationId = _uuid.v4();
        try {
          await _journal?.prepare(operationId, {
            'operation': 'organization',
            'songId': change.songId,
            'beforePath': change.currentPath,
            'afterPath': change.proposedPath,
            'beforeTagsJson': beforeSong.toJson(),
          });
          await _journal?.advance(operationId, FileOperationPhase.executing);
        } catch (error) {
          return Left(
            InfrastructureFailure(
              'Could not persist file operation intent',
              cause: error,
            ),
          );
        }

        Song? writtenTags;
        if (change.tagChanges != null) {
          final writeResult = await _tagEditor
              .writeTags(change.tagChanges!)
              .run();
          final writeFailure = writeResult.fold((f) => f, (_) => null);
          if (writeFailure != null) {
            return Left(writeFailure);
          }
          writtenTags = writeResult.fold((_) => null, (song) => song);
        }

        var afterSnapshot = beforeSong;
        if (change.tagChanges != null) {
          final read = await _tagEditor
              .readTagSnapshot(change.currentPath)
              .run();
          final failure = read.fold((f) => f, (_) => null);
          if (failure != null) return Left(failure);
          afterSnapshot = read.getOrElse((f) => throw StateError(f.message));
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

        try {
          await _journal?.advance(
            operationId,
            FileOperationPhase.fileCommitted,
          );
        } catch (error) {
          return Left(
            InfrastructureFailure(
              'Could not record completed file changes',
              cause: error,
            ),
          );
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
          beforeTagsJson: beforeSong.toJson(),
          afterTagsJson: afterSnapshot.toJson(),
        );

        final job = Job(
          id: operationId,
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
        if (library != null && indexed != null) {
          final refreshed = writtenTags;
          var updated = indexed.copyWith(filePath: afterPath);
          if (refreshed != null) {
            updated = updated.copyWith(
              title: refreshed.title,
              artistName: refreshed.artistName,
              albumTitle: refreshed.albumTitle,
              year: refreshed.year,
              trackNumber: refreshed.trackNumber,
              genre: refreshed.genre,
            );
          }
          final saved = await library.upsertSong(updated).run();
          final saveFailure = saved.fold<AppFailure?>((f) => f, (_) => null);
          if (saveFailure != null) return Left(saveFailure);
        }
        try {
          await _journal?.advance(
            operationId,
            FileOperationPhase.databaseCommitted,
          );
          await _journal?.advance(operationId, FileOperationPhase.completed);
        } catch (error) {
          return Left(
            InfrastructureFailure(
              'Could not finalize file operation journal',
              cause: error,
            ),
          );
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
}

class ApplyOrganizationResult {
  const ApplyOrganizationResult({
    required this.appliedCount,
    required this.undoJobIds,
  });

  final int appliedCount;
  final List<String> undoJobIds;
}
