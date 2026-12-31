import 'dart:async';
import 'dart:io';
import 'dart:isolate';

import 'package:app/application/analyze_audio_integrity_use_case.dart';
import 'package:app/application/detect_duplicates_use_case.dart';
import 'package:app/application/execute_undo_use_case.dart';
import 'package:app/core/errors/app_failure.dart';
import 'package:app/core/logging/app_logger.dart';
import 'package:app/data/settings/job_concurrency_controller.dart';
import 'package:app/domain/dtos/undo_payload.dart';
import 'package:app/domain/entities/job.dart';
import 'package:app/domain/entities/song.dart';
import 'package:app/domain/repositories/i_job_queue_repository.dart';
import 'package:app/domain/repositories/i_music_library_repository.dart';
import 'package:app/domain/repositories/i_tag_editor_repository.dart';
import 'package:app/src/rust/api/audio_inspector.dart';
import 'package:app/src/rust/frb_generated.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';

typedef AudioProbeFn = FutureOr<String> Function({required String path});

/// Executes pending jobs from the persistent queue.
///
/// Import inspection uses an isolated read-only native worker. Existing other
/// job types retain their own execution policies; all use the persistent claim.
///
/// Concurrency is read live from [JobConcurrencyController] so Settings changes
/// apply on the next processPending call without restarting the app.
@lazySingleton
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
  ) : _audioProbe = inspectImportAudio;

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
  final Uuid _uuid = const Uuid();
  Future<void> _batchTail = Future.value();

  /// Calls on the app's singleton queue are serialized. Workers in a batch
  /// still run concurrently, and persisted claims also guard separate executors.
  AppTask<int> processPending({
    int limit = 32,
    int? concurrency,
    String? sessionId,
  }) {
    return TaskEither(() async {
      final prior = _batchTail;
      final done = Completer<void>();
      _batchTail = done.future;
      await prior;
      try {
        final pending =
            (await _jobQueue
                    .listRunnableJobs(limit: limit, sessionId: sessionId)
                    .run())
                .match((failure) => throw failure, (jobs) => jobs);
        final workers = (concurrency ?? _concurrency.parallelWorkers).clamp(
          1,
          8,
        );
        var processed = 0;
        for (var index = 0; index < pending.length; index += workers) {
          final outcomes = await Future.wait(
            pending.skip(index).take(workers).map((job) => execute(job).run()),
          );
          for (final outcome in outcomes) {
            outcome.match(
              (failure) =>
                  _logger.error('Job execution failed', error: failure),
              (job) {
                if (job.status == JobStatus.completed) processed++;
              },
            );
          }
        }
        return Right(processed);
      } catch (error) {
        return Left(
          error is AppFailure
              ? error
              : InfrastructureFailure(
                  'Failed while processing pending jobs',
                  cause: error,
                ),
        );
      } finally {
        done.complete();
      }
    });
  }

  Future<void> _checkpoint(JobRun run) async {
    final active = (await _jobQueue.checkpoint(run).run()).match(
      (failure) => throw failure,
      (value) => value,
    );
    if (!active) throw JobFailure('Job attempt interrupted', jobId: run.job.id);
  }

  /// Every attempt first atomically claims current persisted state, not a
  /// possibly stale snapshot supplied by a widget or an earlier list query.
  AppTask<Job> execute(Job job) => TaskEither(() async {
    JobRun? owned;
    try {
      final run = (await _jobQueue.claim(job.id).run()).match(
        (failure) => throw failure,
        (value) => value,
      );
      if (run == null) {
        final current = (await _jobQueue.getById(job.id).run()).match(
          (failure) => throw failure,
          (value) => value,
        );
        return Left(
          JobFailure(
            'Job is not claimable (${current.status.name})',
            jobId: job.id,
          ),
        );
      }
      owned = run;
      await _checkpoint(run);
      Future<void> Function()? publish;
      switch (run.job.type) {
        case JobType.audioParse:
          publish = await _prepareAudioParse(run.job);
          await _checkpoint(run);
        case JobType.undo:
          await _executeUndoJob(run.job);
        case JobType.fileQuarantine:
          await _executeFileQuarantine(run.job);
        case JobType.audioIntegrityScan:
          publish = () => _executeIntegrityScan(run.job);
        case JobType.duplicateDetection:
          publish = () => _executeDuplicateDetection(run.job);
        default:
          throw UnimplementedFailure(
            'Job type ${run.job.type.name} is not executable yet',
          );
      }
      final completed = await _jobQueue.complete(run, commit: publish).run();
      return Right(
        completed.match((failure) => throw failure, (value) => value),
      );
    } catch (error) {
      final failure = error is AppFailure
          ? error
          : InfrastructureFailure('Job execution failed', cause: error);
      // Never overwrite a new state (paused/pending/cancelled) or someone
      // else's claim. Failure itself is an owned terminal transition.
      if (owned != null) await _jobQueue.fail(owned, failure.message).run();
      return Left(failure);
    } finally {
      if (owned != null) {
        final release = await _jobQueue.release(owned).run();
        release.match(
          (failure) => _logger.error('Job release failed', error: failure),
          (_) {},
        );
      }
    }
  });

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

    final result = await analyze(songId: songId, filePath: filePath).run();
    result.match((failure) => throw failure, (_) {});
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

    final moved = await tagEditor
        .moveFile(sourcePath: source, destinationPath: destination)
        .run();
    moved.match((failure) => throw failure, (_) {});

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

    final library = _library;
    final songId = job.payload['songId'];
    if (library != null && songId != null && songId.isNotEmpty) {
      final existing = await library.getSongById(songId).run();
      await existing.match((_) async {}, (song) async {
        await library.upsertSong(song.copyWith(filePath: destination)).run();
      });
    }
  }

  Future<void> _executeDuplicateDetection(Job job) async {
    final detect = _detectDuplicates;
    if (detect == null) {
      throw const UnimplementedFailure('DetectDuplicatesUseCase is not wired');
    }
    final limit = int.tryParse(job.payload['songLimit'] ?? '') ?? 2000;
    final result = await detect(songLimit: limit).run();
    result.match((failure) => throw failure, (_) {});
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
    final result = await executeUndo(payload).run();
    stopwatch.stop();
    result.match((failure) => throw failure, (_) {});

    _logger.performance(
      'Undo ${payload.operation.name} for ${payload.songId}',
      duration: stopwatch.elapsed,
    );
  }

  Future<Future<void> Function()> _prepareAudioParse(Job job) async {
    final path = job.payload['filePath'];
    if (path == null || path.isEmpty) {
      throw const ValidationFailure('audioParse job missing payload.filePath');
    }
    final stopwatch = Stopwatch()..start();
    await _audioProbe(path: path);
    stopwatch.stop();
    _logger.performance(
      'Audio inspection finished',
      duration: stopwatch.elapsed,
    );

    // No persistence until the lease is rechecked inside the completion
    // transaction. This also serializes the path lookup and song upsert.
    return () async {
      final library = _library;
      if (library == null) return;
      final existing = (await library.findSongByFilePath(path).run()).match(
        (failure) => throw failure,
        (song) => song,
      );
      final now = DateTime.now().toUtc();
      final song =
          existing?.copyWith(lastScannedAt: now) ??
          Song(
            id: _uuid.v4(),
            filePath: path,
            title: p.basenameWithoutExtension(path),
            lastScannedAt: now,
          );
      (await library.upsertSong(song).run()).match(
        (failure) => throw failure,
        (_) {},
      );
    };
  }
}

/// Native deep inspection runs in a short-lived worker isolate, not the UI.
/// Other advertised containers must at least have their container signature;
/// the current Rust inspector does not fully decode those formats.
Future<String> inspectImportAudio({required String path}) async {
  if (await FileSystemEntity.type(path, followLinks: false) !=
      FileSystemEntityType.file) {
    throw const CorruptionFailure('Audio file removed, renamed or unreadable');
  }
  final before = await File(path).stat();
  final List<int> bytes;
  try {
    final handle = await File(path).open();
    try {
      bytes = await handle.read(16);
    } finally {
      await handle.close();
    }
  } on FileSystemException {
    throw const CorruptionFailure('Audio file is unreadable or was removed');
  }
  bool prefix(String signature, [int offset = 0]) =>
      bytes.length >= offset + signature.length &&
      signature.codeUnits.asMap().entries.every(
        (e) => bytes[offset + e.key] == e.value,
      );
  final ext = p.extension(path).toLowerCase();
  final signature = switch (ext) {
    '.wav' => prefix('RIFF') && prefix('WAVE', 8),
    '.flac' => prefix('fLaC'),
    '.mp3' =>
      prefix('ID3') ||
          (bytes.length >= 2 && bytes[0] == 0xff && (bytes[1] & 0xe0) == 0xe0),
    '.ogg' || '.opus' => prefix('OggS'),
    '.m4a' || '.alac' => prefix('ftyp', 4),
    '.aac' =>
      prefix('ADIF') ||
          (bytes.length >= 2 && bytes[0] == 0xff && (bytes[1] & 0xf6) == 0xf0),
    '.aiff' ||
    '.aif' => prefix('FORM') && (prefix('AIFF', 8) || prefix('AIFC', 8)),
    '.wma' =>
      bytes.length >= 16 &&
          List<int>.generate(16, (i) => bytes[i]).join(',') ==
              '48,38,178,117,142,102,207,17,166,217,0,170,0,98,206,108',
    _ => false,
  };
  if (!signature) {
    throw const CorruptionFailure('Audio container header is invalid');
  }
  final inspection = await Isolate.run(() async {
    await RustLib.init();
    try {
      return inspectAudioFile(path: path);
    } finally {
      RustLib.dispose();
    }
  });
  if (!inspection.isReadable || inspection.isCorrupted) {
    throw const CorruptionFailure('Native audio inspection rejected the file');
  }
  final after = await File(path).stat();
  if (after.type != FileSystemEntityType.file ||
      after.size != before.size ||
      after.modified != before.modified) {
    throw const CorruptionFailure(
      'Audio file disappeared or changed during inspection',
    );
  }
  return inspection.format;
}
