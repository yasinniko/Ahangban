import 'package:app/application/audio_operation_registry.dart';
import 'dart:io';

import 'package:app/application/analyze_audio_integrity_use_case.dart';
import 'package:app/application/detect_duplicates_use_case.dart';
import 'package:app/application/execute_undo_use_case.dart';
import 'package:app/core/errors/app_failure.dart';
import 'package:app/core/logging/app_logger.dart';
import 'package:app/data/settings/job_concurrency_controller.dart';
import 'package:app/data/job_queue/file_operation_journal.dart';
import 'package:app/domain/dtos/undo_payload.dart';
import 'package:app/domain/entities/job.dart';
import 'package:app/domain/entities/song.dart';
import 'package:app/domain/repositories/i_job_queue_repository.dart';
import 'package:app/domain/repositories/i_music_library_repository.dart';
import 'package:app/domain/repositories/i_tag_editor_repository.dart';
import 'package:app/domain/repositories/scan_evidence_repository.dart';
import 'package:app/domain/services/metadata_cleaning_service.dart';
import 'package:app/src/rust/api/audio_parser.dart';
import 'package:crypto/crypto.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';

typedef AudioProbeFn = Future<String> Function({required String path});

/// Executes pending jobs from the persistent queue.
///
/// CPU-heavy integrity / hash work is invoked here so it never runs on the UI
/// isolate — callers enqueue jobs and process them via [processPending].
///
/// Concurrency is read live from [JobConcurrencyController] so Settings changes
/// apply on the next processPending call without restarting the app.
@injectable
class JobExecutor {
  JobExecutor(
    this._jobQueue,
    this._logger,
    this._library,
    this._executeUndo,
    this._analyzeIntegrity,
    this._detectDuplicates,
    this._tagEditor,
    this._concurrency,
    this._journal, [
    this._scanEvidence,
  ]) : _audioProbe = parseAudioProbe;

  /// Test constructor that injects a fake probe (avoids native Rust).
  JobExecutor.forTesting(
    this._jobQueue,
    this._logger,
    this._audioProbe, {
    this._library,
    this._executeUndo,
    this._analyzeIntegrity,
    this._detectDuplicates,
    this._tagEditor,
    this._journal,
    this._scanEvidence,
    JobConcurrencyController? concurrency,
  }) : _concurrency = concurrency ?? JobConcurrencyController();

  final IJobQueueRepository _jobQueue;
  final AppLogger _logger;
  final IMusicLibraryRepository? _library;
  final ExecuteUndoUseCase? _executeUndo;
  final AnalyzeAudioIntegrityUseCase? _analyzeIntegrity;
  final DetectDuplicatesUseCase? _detectDuplicates;
  final ITagEditorRepository? _tagEditor;
  final JobConcurrencyController _concurrency;
  final AudioProbeFn _audioProbe;
  final FileOperationJournal? _journal;
  final ScanEvidenceRepository? _scanEvidence;
  final Uuid _uuid = const Uuid();

  /// Processes up to [limit] pending jobs using current worker concurrency.
  ///
  /// [concurrency] overrides the live settings gate (useful in tests).
  AppTask<int> processPending({int limit = 32, int? concurrency}) {
    return TaskEither(() async {
      try {
        final pendingResult = await _jobQueue
            .listJobs(status: JobStatus.pending, limit: limit)
            .run();

        final pending = pendingResult.match(
          (failure) => throw failure,
          (jobs) => jobs,
        );

        final workers = (concurrency ?? _concurrency.parallelWorkers).clamp(
          1,
          8,
        );
        _logger.debug(
          'Processing ${pending.length} pending jobs '
          '(workers=$workers)',
        );

        var processed = 0;
        var index = 0;
        while (index < pending.length) {
          final chunk = pending
              .skip(index)
              .take(workers)
              .toList(growable: false);
          index += chunk.length;

          final outcomes = await Future.wait(
            chunk.map((job) => execute(job).run()),
          );

          for (var i = 0; i < outcomes.length; i++) {
            outcomes[i].match((failure) {
              _logger.error(
                'Job execution failed: ${chunk[i].id}',
                error: failure,
              );
            }, (_) => processed++);
          }
        }
        return Right(processed);
      } catch (error) {
        if (error is AppFailure) {
          return Left(error);
        }
        return Left(
          InfrastructureFailure(
            'Failed while processing pending jobs',
            cause: error,
          ),
        );
      }
    });
  }

  /// Executes a single job (checks status transitions carefully).
  AppTask<Job> execute(Job job) {
    return TaskEither(() async {
      try {
        if (job.status == JobStatus.cancelled ||
            job.status == JobStatus.completed) {
          return Right(job);
        }
        if (job.status == JobStatus.paused) {
          throw JobFailure('Paused job cannot execute', jobId: job.id);
        }

        final runningResult = await _jobQueue
            .updateProgress(job.id, 0.01)
            .run();
        runningResult.match((failure) => throw failure, (_) {});

        switch (job.type) {
          case JobType.audioParse:
            await _executeAudioParse(job);
          case JobType.undo:
            await _executeUndoJob(job);
          case JobType.audioIntegrityScan:
            await _executeIntegrityScan(job);
          case JobType.duplicateDetection:
            await _executeDuplicateDetection(job);
          case JobType.fileQuarantine:
            await _executeFileQuarantine(job);
          default:
            throw UnimplementedFailure(
              'Job type ${job.type.name} is not executable yet',
            );
        }

        final completed = await _jobQueue.markCompleted(job.id).run();
        return completed.match(Left.new, Right.new);
      } catch (error) {
        final failure = error is AppFailure
            ? error
            : InfrastructureFailure('Job execution failed', cause: error);
        final failed = await _jobQueue
            .markFailed(job.id, failure.message)
            .run();
        final cancelled = failed.toOption().toNullable();
        if (cancelled?.status == JobStatus.cancelled) return Right(cancelled!);
        return Left(failure);
      }
    });
  }

  Future<void> _executeIntegrityScan(Job job) async {
    final analyze = _analyzeIntegrity;
    if (analyze == null) {
      throw const UnimplementedFailure(
        'AnalyzeAudioIntegrityUseCase is not wired',
      );
    }
    final filePath = job.payload['filePath'];
    final songId = job.payload['songId'];
    if (filePath == null ||
        filePath.isEmpty ||
        songId == null ||
        songId.isEmpty) {
      throw const ValidationFailure(
        'audioIntegrityScan requires payload.songId and payload.filePath',
      );
    }

    final operationId = analyze.supportsNativeCancellation
        ? AudioOperationRegistry.start(job.id)
        : null;
    try {
      final current = await _jobQueue.getById(job.id).run();
      current.match((failure) => throw failure, (value) {
        if (value.status == JobStatus.cancelled) {
          throw JobFailure('Audio operation cancelled', jobId: job.id);
        }
      });
      final result = await analyze(
        songId: songId,
        filePath: filePath,
        operationId: operationId,
        isCancelled: () => AudioOperationRegistry.cancelled(job.id),
      ).run();
      result.match((failure) => throw failure, (_) {});
    } finally {
      if (operationId != null) {
        AudioOperationRegistry.finish(job.id, operationId);
      }
    }

    final progress = await _jobQueue.updateProgress(job.id, 0.9).run();
    progress.match((failure) => throw failure, (_) {});
  }

  Future<void> _executeFileQuarantine(Job job) async {
    final tagEditor = _tagEditor;
    if (tagEditor == null) {
      throw const UnimplementedFailure('ITagEditorRepository is not wired');
    }
    final source = job.payload['sourcePath'];
    final destination = job.payload['destinationPath'];
    if (source == null ||
        source.isEmpty ||
        destination == null ||
        destination.isEmpty) {
      throw const ValidationFailure(
        'fileQuarantine requires sourcePath and destinationPath',
      );
    }

    final library = _library;
    final songId = job.payload['songId'];
    final indexed = await _findIndexedSong(songId);
    if (indexed != null && !p.equals(indexed.filePath, source)) {
      throw const ConflictFailure('Indexed quarantine source changed');
    }

    if (job.payload.containsKey('duplicateGroupId')) {
      final keepId = job.payload['keepSongId'];
      final keepPath = job.payload['keepPath'];
      final keep = await _findIndexedSong(keepId);
      if (indexed == null ||
          keep == null ||
          keepId == songId ||
          keepPath == null ||
          !p.equals(keepPath, keep.filePath)) {
        throw const ConflictFailure('Retained file could not be verified');
      }
      final retained = File(keepPath);
      final candidate = File(source);
      final retainedPath = await retained.resolveSymbolicLinks();
      final candidatePath = await candidate.resolveSymbolicLinks();
      if (p.equals(retainedPath, candidatePath) ||
          await FileSystemEntity.identical(retainedPath, candidatePath)) {
        throw const ConflictFailure('Candidate refers to the retained file');
      }
      final retainedStat = await retained.stat();
      final candidateStat = await candidate.stat();
      final retainedHash = await sha256.bind(retained.openRead()).single;
      final candidateHash = await sha256.bind(candidate.openRead()).single;
      if (retainedHash != candidateHash ||
          !_sameFileStamp(retainedStat, await retained.stat()) ||
          !_sameFileStamp(candidateStat, await candidate.stat())) {
        throw const ConflictFailure(
          'Candidate is not a stable, byte-identical copy',
        );
      }
    }

    final operationId = 'quarantine-${job.id}';
    await _journal?.prepare(operationId, job.payload);
    await _journal?.advance(operationId, FileOperationPhase.executing);

    final moved = await tagEditor
        .moveFile(sourcePath: source, destinationPath: destination)
        .run();
    moved.match((failure) => throw failure, (_) {});
    await _journal?.advance(operationId, FileOperationPhase.fileCommitted);

    // Persist a paused undo snapshot so the user can restore.
    final undo = UndoPayload(
      operation: UndoOperation.move,
      songId: job.payload['songId'] ?? 'unknown',
      beforePath: source,
      afterPath: destination,
    );
    final undoJob = Job(
      id: _uuid.v4(),
      type: JobType.undo,
      status: JobStatus.paused,
      createdAt: DateTime.now().toUtc(),
      payload: undo.toJobPayload(),
    );
    final enqueued = await _jobQueue.enqueue(undoJob).run();
    enqueued.match((failure) => throw failure, (_) {});

    if (library != null && indexed != null) {
      final saved = await library
          .upsertSong(indexed.copyWith(filePath: destination))
          .run();
      saved.match((failure) => throw failure, (_) {});
    }

    await _journal?.advance(operationId, FileOperationPhase.databaseCommitted);
    await _journal?.advance(operationId, FileOperationPhase.completed);

    final progress = await _jobQueue.updateProgress(job.id, 0.9).run();
    progress.match((failure) => throw failure, (_) {});
  }

  Future<void> _executeDuplicateDetection(Job job) async {
    final detect = _detectDuplicates;
    if (detect == null) {
      throw const UnimplementedFailure('DetectDuplicatesUseCase is not wired');
    }
    final limit = int.tryParse(job.payload['songLimit'] ?? '') ?? 2000;
    final result = await detect(songLimit: limit).run();
    result.match((failure) => throw failure, (_) {});
    final progress = await _jobQueue.updateProgress(job.id, 0.9).run();
    progress.match((failure) => throw failure, (_) {});
  }

  Future<void> _executeUndoJob(Job job) async {
    final executeUndo = _executeUndo;
    if (executeUndo == null) {
      throw const UnimplementedFailure('ExecuteUndoUseCase is not wired');
    }
    final payload = UndoPayload.tryFromJobPayload(job.payload);
    if (payload == null) {
      throw const ValidationFailure('undo job missing valid UndoPayload');
    }

    final stopwatch = Stopwatch()..start();
    final library = _library;
    final indexed = await _findIndexedSong(payload.songId);
    if (indexed != null &&
        !p.equals(indexed.filePath, payload.beforePath) &&
        !p.equals(indexed.filePath, payload.afterPath)) {
      throw const ConflictFailure('Indexed undo source changed');
    }
    final operationId = 'undo-${job.id}';
    await _journal?.prepare(operationId, job.payload);
    await _journal?.advance(operationId, FileOperationPhase.executing);
    final result = await executeUndo(payload).run();
    stopwatch.stop();
    result.match((failure) => throw failure, (_) {});
    await _journal?.advance(operationId, FileOperationPhase.fileCommitted);

    if (library != null && indexed != null) {
      var restored = indexed.copyWith(filePath: payload.beforePath);
      final tagEditor = _tagEditor;
      if (payload.beforeTagsJson != payload.afterTagsJson &&
          tagEditor != null) {
        final read = await tagEditor.readTags(payload.beforePath).run();
        final tags = read.match((failure) => throw failure, (tags) => tags);
        restored = restored.copyWith(
          title: tags.title,
          artistName: tags.artistName,
          albumTitle: tags.albumTitle,
          year: tags.year,
          trackNumber: tags.trackNumber,
          genre: tags.genre,
        );
      }
      final saved = await library.upsertSong(restored).run();
      saved.match((failure) => throw failure, (_) {});
    }

    _logger.performance(
      'Undo ${payload.operation.name} for ${payload.songId}',
      duration: stopwatch.elapsed,
    );

    await _journal?.advance(operationId, FileOperationPhase.databaseCommitted);
    await _journal?.advance(operationId, FileOperationPhase.completed);

    final progress = await _jobQueue.updateProgress(job.id, 0.9).run();
    progress.match((failure) => throw failure, (_) {});
  }

  bool _sameFileStamp(FileStat before, FileStat after) =>
      before.type == FileSystemEntityType.file &&
      after.type == FileSystemEntityType.file &&
      before.size == after.size &&
      before.modified == after.modified &&
      before.changed == after.changed;

  Future<Song?> _findIndexedSong(String? id) async {
    final library = _library;
    if (library == null || id == null || id.isEmpty || id == 'unknown') {
      return null;
    }
    final lookup = await library.getSongById(id).run();
    return lookup.match((failure) {
      if (failure is NotFoundFailure) return null;
      throw failure;
    }, (song) => song);
  }

  Future<void> _executeAudioParse(Job job) async {
    final filePath = job.payload['filePath'];
    if (filePath == null || filePath.isEmpty) {
      throw const ValidationFailure('audioParse job missing payload.filePath');
    }

    final evidence = _scanEvidence;
    final before = evidence == null ? null : await ScanFileStamp.read(filePath);
    if (evidence != null) {
      final cleared = await evidence.clearScanEvidence(filePath).run();
      cleared.match((failure) => throw failure, (_) {});
    }
    final stopwatch = Stopwatch()..start();
    final probe = await _audioProbe(path: filePath);
    stopwatch.stop();

    _logger.performance(
      'Rust parseAudioProbe for $filePath -> $probe',
      duration: stopwatch.elapsed,
    );

    // Read ID3/file tags via tag editor if available
    Song? tagSong;
    var tagsReadSuccessfully = true;
    final tagEditor = _tagEditor;
    if (tagEditor != null) {
      final tagRes = await tagEditor.readTags(filePath).run();
      tagSong = tagRes.fold((_) {
        tagsReadSuccessfully = false;
        return null;
      }, (s) => s);
    }

    // Clean and validate tags vs filename
    final cleaner = MetadataCleaningService();
    final queryInfo = cleaner.buildQueryInfo(
      filePath: filePath,
      rawTitle: tagSong?.title,
      rawArtist: tagSong?.artistName,
    );

    final after = evidence == null ? null : await ScanFileStamp.read(filePath);
    if (evidence != null && (before == null || after == null || !before.matches(after))) {
      throw const ConflictFailure('File changed during audio parsing');
    }
    final library = _library;
    if (library != null) {
      final existing = await library.findSongByFilePath(filePath).run();
      final existingSong = existing.match(
        (failure) => throw failure,
        (song) => song,
      );

      if (!tagsReadSuccessfully && existingSong != null) {
        throw const InfrastructureFailure('Could not read tags; existing song retained');
      }

      final finalTitle = (queryInfo.cleanedTitle?.isNotEmpty == true)
          ? queryInfo.cleanedTitle!
          : p.basenameWithoutExtension(filePath);

      final finalArtist = queryInfo.isTagSuspicious
          ? queryInfo.cleanedArtist
          : (queryInfo.cleanedArtist ?? tagSong?.artistName);

      final song = Song(
        id: existingSong?.id ?? _uuid.v4(),
        filePath: filePath,
        title: finalTitle,
        artistName: finalArtist,
        albumTitle: queryInfo.isTagSuspicious ? null : tagSong?.albumTitle,
        trackNumber: tagSong?.trackNumber,
        year: tagSong?.year,
        genre: tagSong?.genre,
        lastScannedAt: DateTime.now().toUtc(),
      );

      final upserted = await library.upsertSong(song).run();
      upserted.match((failure) => throw failure, (_) {});
      if (evidence != null && before != null && tagsReadSuccessfully) {
        if (after != null && before.matches(after)) {
          final written = await evidence.writeScanEvidence(filePath, song.id, before).run();
          written.match((failure) => throw failure, (_) {});
        }
      }
    }

    final progress = await _jobQueue.updateProgress(job.id, 0.9).run();
    progress.match((failure) => throw failure, (_) {});
  }
}
