import 'package:app/core/errors/app_failure.dart';
import 'package:app/core/logging/app_logger.dart';
import 'package:app/domain/entities/duplicate_group.dart';
import 'package:app/domain/entities/job.dart';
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
      final keep = retained.getOrElse((f) => throw f);
      final jobs = <Job>[];
      for (final member in group.members) {
        if (member.songId == keepSongId) {
          continue;
        }
        final songResult = await _library.getSongById(member.songId).run();
        final failure = songResult.fold<AppFailure?>((f) => f, (_) => null);
        if (failure != null) return Left(failure);
        final song = songResult.getOrElse((f) => throw f);
        if (p.equals(keep.filePath, song.filePath)) {
          return const Left(
            ConflictFailure('Two records refer to the retained path'),
          );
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
            'keepSongId': keep.id,
            'keepPath': keep.filePath,
          },
        );
        jobs.add(job);
      }

      for (final job in jobs) {
        final result = await _jobQueue.enqueue(job).run();
        final failure = result.fold<AppFailure?>((f) => f, (_) => null);
        if (failure != null) {
          return Left(failure);
        }
      }

      final removed = await _integrity.removeDuplicateGroup(group.id).run();
      final removeFailure = removed.fold<AppFailure?>((f) => f, (_) => null);
      if (removeFailure != null) {
        return Left(removeFailure);
      }

      _logger.debug(
        'Duplicate group ${group.id} resolved; keep=$keepSongId '
        'quarantineJobs=${jobs.length}',
      );
      return Right(jobs.length);
    });
  }

  /// Only exact candidates qualify. The worker independently verifies the
  /// retained file and the candidate immediately before quarantine.
  AppTask<int> autoResolveAll(List<DuplicateGroup> groups) {
    return TaskEither(() async {
      var queued = 0;
      for (final group in groups) {
        final keep = group.recommendedSongId;
        if (group.matchStrategy != DuplicateMatchStrategy.audioHash ||
            keep == null) {
          continue;
        }
        final result = await resolveGroup(group: group, keepSongId: keep).run();
        final failure = result.fold<AppFailure?>((f) => f, (_) => null);
        if (failure != null) return Left(failure);
        queued += result.getOrElse((f) => throw f);
      }
      return Right(queued);
    });
  }
}
