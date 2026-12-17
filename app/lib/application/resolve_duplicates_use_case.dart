import 'package:app/core/errors/app_failure.dart';
import 'package:app/core/logging/app_logger.dart';
import 'package:app/domain/entities/duplicate_group.dart';
import 'package:app/domain/entities/job.dart';
import 'package:app/domain/entities/song.dart';
import 'package:app/domain/repositories/i_integrity_repository.dart';
import 'package:app/domain/repositories/i_job_queue_repository.dart';
import 'package:app/domain/repositories/i_music_library_repository.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';

/// Enqueues quarantine jobs for non-kept duplicate members (Job Queue only).
@injectable
class ResolveDuplicatesUseCase {
  ResolveDuplicatesUseCase(
    this._integrity,
    this._library,
    this._jobQueue,
    this._logger,
  ) : _uuid = const Uuid();

  ResolveDuplicatesUseCase.forTesting(
    this._integrity,
    this._library,
    this._jobQueue,
    this._logger, {
    Uuid? uuid,
  }) : _uuid = uuid ?? const Uuid();

  final IIntegrityRepository _integrity;
  final IMusicLibraryRepository _library;
  final IJobQueueRepository _jobQueue;
  final AppLogger _logger;
  final Uuid _uuid;

  /// Resolve a single group: keep [keepSongId], quarantine the rest.
  AppTask<int> resolveGroup({
    required DuplicateGroup group,
    required String keepSongId,
  }) {
    return TaskEither(() async {
      if (group.matchStrategy == DuplicateMatchStrategy.durationBitrate) {
        return const Left(
          ValidationFailure(
            'Low-confidence duplicate group (duration/bitrate only) cannot be resolved automatically to prevent data loss.',
          ),
        );
      }

      final ids = group.members.map((member) => member.songId).toSet();
      if (ids.length < 2 ||
          ids.length != group.members.length ||
          !ids.contains(keepSongId)) {
        return const Left(ValidationFailure('Choose a valid member to keep'));
      }
      final retained = await _library.getSongById(keepSongId).run();
      final retainedFailure = retained.fold<AppFailure?>((f) => f, (_) => null);
      if (retainedFailure != null) {
        return Left(retainedFailure);
      }
      var enqueued = 0;
      for (final member in group.members) {
        if (member.songId == keepSongId) {
          continue;
        }
        final songResult = await _library.getSongById(member.songId).run();
        final song = songResult.fold<Song?>((_) => null, (s) => s);
        if (song == null) {
          continue;
        }
        final trashPath = p.join(
          p.dirname(song.filePath),
          '.musesync-trash',
          p.basename(song.filePath),
        );
        final job = Job(
          id: _uuid.v4(),
          type: JobType.fileQuarantine,
          status: JobStatus.pending,
          createdAt: DateTime.now().toUtc(),
          payload: {
            'songId': song.id,
            'sourcePath': song.filePath,
            'destinationPath': trashPath,
            'duplicateGroupId': group.id,
          },
        );
        final result = await _jobQueue.enqueue(job).run();
        final failure = result.fold<AppFailure?>((f) => f, (_) => null);
        if (failure != null) {
          return Left(failure);
        }
        enqueued++;
      }

      final removed = await _integrity.removeDuplicateGroup(group.id).run();
      final removeFailure = removed.fold<AppFailure?>((f) => f, (_) => null);
      if (removeFailure != null) {
        return Left(removeFailure);
      }

      _logger.debug(
        'Duplicate group ${group.id} resolved; keep=$keepSongId '
        'quarantineJobs=$enqueued',
      );
      return Right(enqueued);
    });
  }

  /// Automated quarantine is intentionally unavailable until each member
  /// is independently verified against the retained file.
  AppTask<int> autoResolveAll(List<DuplicateGroup> groups) {
    return TaskEither.left(
      const ValidationFailure(
        'Automatic quarantine is disabled; review duplicate candidates individually',
      ),
    );
  }
}
