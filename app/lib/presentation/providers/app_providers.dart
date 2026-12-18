import 'package:app/application/audio_operation_registry.dart';
import 'dart:io';

import 'package:app/application/scan_and_enqueue_use_case.dart';
import 'package:app/core/errors/app_failure.dart';
import 'package:app/data/job_queue/job_executor.dart';
import 'package:app/data/scanner/missing_media_reporter.dart';
import 'package:app/di/service_locator.dart';
import 'package:app/domain/dtos/undo_payload.dart';
import 'package:app/domain/entities/job.dart';
import 'package:app/domain/entities/song.dart';
import 'package:app/domain/repositories/i_job_queue_repository.dart';
import 'package:app/domain/repositories/i_music_library_repository.dart';
import 'package:app/presentation/core/failure_mapper.dart';
import 'package:app/presentation/core/ui_message.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final jobQueueRepositoryProvider = Provider<IJobQueueRepository>(
  (ref) => getIt<IJobQueueRepository>(),
);

final musicLibraryRepositoryProvider = Provider<IMusicLibraryRepository>(
  (ref) => getIt<IMusicLibraryRepository>(),
);

final jobExecutorProvider = Provider<JobExecutor>(
  (ref) => getIt<JobExecutor>(),
);

/// Live job list from Drift (background isolate), filtered in presentation.
final jobsStreamProvider = StreamProvider<List<Job>>((ref) {
  return ref.watch(jobQueueRepositoryProvider).watchJobs();
});

final jobsByStatusProvider = Provider.family<AsyncValue<List<Job>>, JobStatus?>(
  (ref, status) {
    final asyncJobs = ref.watch(jobsStreamProvider);
    return asyncJobs.whenData((jobs) {
      if (status == null) {
        return jobs;
      }
      return jobs.where((job) => job.status == status).toList(growable: false);
    });
  },
);

/// Live library songs (bounded watch; UI still virtualizes).
final songsStreamProvider = StreamProvider<List<Song>>((ref) {
  return ref.watch(musicLibraryRepositoryProvider).watchSongs();
});

final jobActionsProvider = NotifierProvider<JobActionsController, void>(
  JobActionsController.new,
);

/// Presentation controller for job queue mutations (no widget business logic).
class JobActionsController extends Notifier<void> {
  @override
  void build() {}

  IJobQueueRepository get _repo => ref.read(jobQueueRepositoryProvider);
  UiMessageController get _messages => ref.read(uiMessageProvider.notifier);

  Future<void> pause(String jobId) => _run(_repo.pause(jobId));
  Future<void> resume(String jobId) => _run(_repo.resume(jobId));
  Future<void> cancel(String jobId) async {
    await _run(
      _repo.cancel(jobId),
      onSuccess: (_) => AudioOperationRegistry.cancel(jobId),
    );
  }

  /// Dispatches / executes an [UndoPayload] job from the Operations Queue.
  Future<void> runUndo(Job job) async {
    final payload = UndoPayload.tryFromJobPayload(job.payload);
    if (job.type != JobType.undo || payload == null) {
      _messages.show('This job has no undo snapshot.', isError: true);
      return;
    }

    Job runnable = job;
    if (job.status == JobStatus.paused) {
      final resumed = await _repo.resume(job.id).run();
      final failure = resumed.fold<AppFailure?>((f) => f, (_) => null);
      if (failure != null) {
        _messages.show(FailureMapper.toUserMessage(failure), isError: true);
        return;
      }
      runnable = resumed.getOrElse((l) => throw StateError(l.message));
    }

    if (runnable.status != JobStatus.pending &&
        runnable.status != JobStatus.running) {
      final fresh = Job(
        id: '${job.id}-replay',
        type: JobType.undo,
        status: JobStatus.pending,
        createdAt: DateTime.now().toUtc(),
        payload: payload.toJobPayload(),
      );
      final enqueued = await _repo.enqueue(fresh).run();
      final enqueueFailure = enqueued.fold<AppFailure?>((f) => f, (_) => null);
      if (enqueueFailure != null) {
        _messages.show(
          FailureMapper.toUserMessage(enqueueFailure),
          isError: true,
        );
        return;
      }
      runnable = enqueued.getOrElse((l) => throw StateError(l.message));
    }

    final executed = await ref
        .read(jobExecutorProvider)
        .execute(runnable)
        .run();
    executed.match(
      (failure) =>
          _messages.show(FailureMapper.toUserMessage(failure), isError: true),
      (_) => _messages.show(
        'Undo completed for ${payload.songId.substring(0, 8)}…',
      ),
    );
  }

  Future<void> _run(AppTask<Job> task, {void Function(Job)? onSuccess}) async {
    final result = await task.run();
    result.match(
      (failure) =>
          _messages.show(FailureMapper.toUserMessage(failure), isError: true),
      (job) {
        onSuccess?.call(job);
        _messages.show(
          'Job ${job.id.substring(0, 8)}… is now ${job.status.name}',
        );
      },
    );
  }
}

final libraryPagingProvider =
    NotifierProvider<LibraryPagingController, LibraryPageState>(
      LibraryPagingController.new,
    );

class LibraryPageState {
  const LibraryPageState({
    this.songs = const [],
    this.isLoading = false,
    this.hasMore = true,
    this.errorMessage,
    this.query = '',
    this.genre,
    this.year,
  });

  final List<Song> songs;
  final bool isLoading;
  final bool hasMore;
  final String? errorMessage;
  final String query;
  final String? genre;
  final int? year;

  LibraryPageState copyWith({
    List<Song>? songs,
    bool? isLoading,
    bool? hasMore,
    String? errorMessage,
    bool clearError = false,
    String? query,
    String? genre,
    int? year,
    bool clearGenre = false,
    bool clearQuery = false,
    bool clearYear = false,
  }) {
    return LibraryPageState(
      songs: songs ?? this.songs,
      isLoading: isLoading ?? this.isLoading,
      hasMore: hasMore ?? this.hasMore,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      query: clearQuery ? '' : (query ?? this.query),
      genre: clearGenre ? null : (genre ?? this.genre),
      year: clearYear ? null : (year ?? this.year),
    );
  }
}

/// Lazy page loader for large libraries (page size keeps memory bounded).
class LibraryPagingController extends Notifier<LibraryPageState> {
  static const pageSize = 80;

  @override
  LibraryPageState build() {
    // Seed from stream when available; paging remains for incremental loads.
    ref.listen(songsStreamProvider, (previous, next) {
      next.whenData((songs) {
        if (state.songs.isEmpty && songs.isNotEmpty) {
          state = state.copyWith(
            songs: songs,
            hasMore: songs.length >= pageSize,
            clearError: true,
          );
        }
      });
    });
    return const LibraryPageState();
  }

  Future<void> loadInitial() async {
    if (state.isLoading) {
      return;
    }
    state = state.copyWith(isLoading: true, clearError: true);
    final result = await ref
        .read(musicLibraryRepositoryProvider)
        .listSongs(limit: pageSize, offset: 0)
        .run();
    result.match(
      (failure) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: FailureMapper.toUserMessage(failure),
        );
        ref
            .read(uiMessageProvider.notifier)
            .show(FailureMapper.toUserMessage(failure), isError: true);
      },
      (songs) {
        state = state.copyWith(
          songs: songs,
          isLoading: false,
          hasMore: songs.length >= pageSize,
        );
      },
    );
  }

  Future<void> loadMore() async {
    if (state.isLoading || !state.hasMore) {
      return;
    }
    state = state.copyWith(isLoading: true, clearError: true);
    final result = await ref
        .read(musicLibraryRepositoryProvider)
        .listSongs(limit: pageSize, offset: state.songs.length)
        .run();
    result.match(
      (failure) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: FailureMapper.toUserMessage(failure),
        );
        ref
            .read(uiMessageProvider.notifier)
            .show(FailureMapper.toUserMessage(failure), isError: true);
      },
      (page) {
        state = state.copyWith(
          songs: [...state.songs, ...page],
          isLoading: false,
          hasMore: page.length >= pageSize,
        );
      },
    );
  }
}

final librarySearchProvider =
    NotifierProvider<LibrarySearchController, LibraryPageState>(
      LibrarySearchController.new,
    );

/// Search paging is isolated from organization/template consumers.
class LibrarySearchController extends Notifier<LibraryPageState> {
  static const pageSize = LibraryPagingController.pageSize;
  int _generation = 0;

  @override
  LibraryPageState build() => const LibraryPageState();

  Future<void> search({
    String? query,
    String? genre,
    int? year,
    bool clear = false,
    bool clearGenre = false,
    bool clearYear = false,
  }) async {
    final generation = ++_generation;
    state = state.copyWith(
      songs: const [],
      query: clear ? '' : (query ?? state.query),
      genre: clear || clearGenre ? null : (genre ?? state.genre),
      year: clear || clearYear ? null : (year ?? state.year),
      clearGenre: clear || clearGenre,
      clearYear: clear || clearYear,
      isLoading: false,
      hasMore: true,
      clearError: true,
    );
    await _loadInitial(generation);
  }

  Future<void> loadInitial() {
    if (state.isLoading) return Future.value();
    return _loadInitial(++_generation);
  }

  Future<void> _loadInitial(int generation) async {
    if (state.isLoading) return;
    state = state.copyWith(isLoading: true, clearError: true);
    final result = await ref
        .read(musicLibraryRepositoryProvider)
        .searchSongs(
          query: state.query,
          genre: state.genre,
          year: state.year,
          limit: pageSize,
          offset: 0,
        )
        .run();
    if (generation != _generation) return;
    result.match(
      (failure) => state = state.copyWith(
        isLoading: false,
        errorMessage: FailureMapper.toUserMessage(failure),
      ),
      (songs) => state = state.copyWith(
        songs: songs,
        isLoading: false,
        hasMore: songs.length >= pageSize,
      ),
    );
  }

  Future<void> loadMore() async {
    if (state.isLoading || !state.hasMore) return;
    final generation = _generation;
    state = state.copyWith(isLoading: true, clearError: true);
    final result = await ref
        .read(musicLibraryRepositoryProvider)
        .searchSongs(
          query: state.query,
          genre: state.genre,
          year: state.year,
          limit: pageSize,
          offset: state.songs.length,
        )
        .run();
    if (generation != _generation) return;
    result.match(
      (failure) => state = state.copyWith(
        isLoading: false,
        errorMessage: FailureMapper.toUserMessage(failure),
      ),
      (songs) => state = state.copyWith(
        songs: [...state.songs, ...songs],
        isLoading: false,
        hasMore: songs.length >= pageSize,
      ),
    );
  }
}

final scanAndEnqueueUseCaseProvider = Provider<ScanAndEnqueueUseCase>(
  (ref) => getIt<ScanAndEnqueueUseCase>(),
);

class ScanState {
  const ScanState({
    this.isScanning = false,
    this.isCancelling = false,
    this.scanSessionId = 0,
    this.enqueuedCount = 0,
    this.pendingJobs = 0,
    this.runningJobs = 0,
    this.completedJobs = 0,
    this.failedJobs = 0,
    this.errorMessage,
    this.missingReport,
  });

  final bool isScanning;
  final bool isCancelling;
  final int scanSessionId;
  final int enqueuedCount;
  final int pendingJobs;
  final int runningJobs;
  final int completedJobs;
  final int failedJobs;
  final String? errorMessage;
  final MissingMediaReport? missingReport;

  ScanState copyWith({
    bool? isScanning,
    bool? isCancelling,
    int? scanSessionId,
    int? enqueuedCount,
    int? pendingJobs,
    int? runningJobs,
    int? completedJobs,
    int? failedJobs,
    String? errorMessage,
    bool clearError = false,
    MissingMediaReport? missingReport,
  }) {
    return ScanState(
      isScanning: isScanning ?? this.isScanning,
      isCancelling: isCancelling ?? this.isCancelling,
      scanSessionId: scanSessionId ?? this.scanSessionId,
      enqueuedCount: enqueuedCount ?? this.enqueuedCount,
      pendingJobs: pendingJobs ?? this.pendingJobs,
      runningJobs: runningJobs ?? this.runningJobs,
      completedJobs: completedJobs ?? this.completedJobs,
      failedJobs: failedJobs ?? this.failedJobs,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      missingReport: missingReport ?? this.missingReport,
    );
  }
}

final scanNotifierProvider = NotifierProvider<ScanController, ScanState>(
  ScanController.new,
);

class ScanController extends Notifier<ScanState> {
  int _currentSessionId = 0;
  bool _isMounted = true;

  @override
  ScanState build() {
    _isMounted = true;
    ref.onDispose(() {
      _isMounted = false;
      _currentSessionId++;
    });
    return const ScanState();
  }

  Future<void> startScan(String rootPath, {bool force = false}) async {
    if (state.isScanning || state.isCancelling) {
      return;
    }

    state = const ScanState();

    final trimmed = rootPath.trim();
    if (trimmed.isEmpty) {
      const msg = 'Directory path cannot be empty.';
      state = state.copyWith(errorMessage: msg);
      ref.read(uiMessageProvider.notifier).show(msg, isError: true);
      return;
    }

    final dir = Directory(trimmed);
    if (!dir.existsSync()) {
      final msg = 'Directory does not exist: $trimmed';
      state = state.copyWith(errorMessage: msg);
      ref.read(uiMessageProvider.notifier).show(msg, isError: true);
      return;
    }

    final sessionId = ++_currentSessionId;
    state = ScanState(isScanning: true, scanSessionId: sessionId);

    // 1. Capture existing job IDs prior to scan
    final repo = ref.read(jobQueueRepositoryProvider);
    final initialJobsResult = await repo.listJobs().run();
    if (!_isMounted || _currentSessionId != sessionId) {
      return;
    }

    final existingJobIds = initialJobsResult
        .getOrElse((_) => [])
        .map((j) => j.id)
        .toSet();

    // 2. Run ScanAndEnqueueUseCase
    final useCase = ref.read(scanAndEnqueueUseCaseProvider);
    final scanResult = await useCase(trimmed, force: force).run();
    if (!_isMounted || _currentSessionId != sessionId) {
      return;
    }

    await scanResult.match(
      (failure) async {
        final msg = FailureMapper.toUserMessage(failure);
        if (_isMounted && _currentSessionId == sessionId) {
          state = state.copyWith(
            isScanning: false,
            isCancelling: false,
            errorMessage: msg,
          );
          ref.read(uiMessageProvider.notifier).show(msg, isError: true);
        }
      },
      (count) async {
        if (!_isMounted || _currentSessionId != sessionId) {
          return;
        }

        state = state.copyWith(enqueuedCount: count);
        ref
            .read(uiMessageProvider.notifier)
            .show('Enqueued $count audio parse job(s).');

        final executor = ref.read(jobExecutorProvider);

        int consecutiveNoProgressIterations = 0;
        int lastProcessedTotal = -1;

        while (_isMounted &&
            _currentSessionId == sessionId &&
            !state.isCancelling) {
          final jobsResult = await repo.listJobs().run();
          if (!_isMounted || _currentSessionId != sessionId) {
            return;
          }

          final allJobs = jobsResult.getOrElse((_) => []);
          // Filter ONLY jobs created in this scan session
          final sessionJobs = allJobs
              .where((j) => !existingJobIds.contains(j.id))
              .toList();

          final pending = sessionJobs
              .where((j) => j.status == JobStatus.pending)
              .length;
          final running = sessionJobs
              .where((j) => j.status == JobStatus.running)
              .length;
          final completed = sessionJobs
              .where((j) => j.status == JobStatus.completed)
              .length;
          final failed = sessionJobs
              .where((j) => j.status == JobStatus.failed)
              .length;

          state = state.copyWith(
            pendingJobs: pending,
            runningJobs: running,
            completedJobs: completed,
            failedJobs: failed,
          );

          // Termination condition: no session jobs pending or running
          if (pending == 0 && running == 0) {
            break;
          }

          // Safety guard: check progress
          final currentTotal = completed + failed;
          if (currentTotal == lastProcessedTotal) {
            consecutiveNoProgressIterations++;
          } else {
            consecutiveNoProgressIterations = 0;
            lastProcessedTotal = currentTotal;
          }

          if (consecutiveNoProgressIterations >= 200) {
            const msg =
                'Scan safety timeout: No progress made after 200 attempts.';
            state = state.copyWith(errorMessage: msg);
            ref.read(uiMessageProvider.notifier).show(msg, isError: true);
            break;
          }

          final processed = await executor.processPending(limit: 32).run();
          if (!_isMounted || _currentSessionId != sessionId) {
            return;
          }

          final batchCount = processed.getOrElse((_) => 0);
          if (batchCount == 0) {
            await Future.delayed(const Duration(milliseconds: 50));
          }
        }

        if (!_isMounted || _currentSessionId != sessionId) {
          return;
        }

        MissingMediaReport? missingReport;
        if (!state.isCancelling &&
            state.errorMessage == null &&
            state.failedJobs == 0) {
          try {
            missingReport = await MissingMediaReporter().report(
              trimmed,
              ref.read(musicLibraryRepositoryProvider),
              isCancelled: () =>
                  !_isMounted ||
                  _currentSessionId != sessionId ||
                  state.isCancelling,
            );
          } catch (_) {
            // Reporting is optional and must not turn a scan into a missing-file claim.
          }
          if (!_isMounted || _currentSessionId != sessionId) {
            return;
          }
        }

        if (state.isCancelling) {
          ref
              .read(uiMessageProvider.notifier)
              .show('Scan processing stopped by user.');
        } else if (state.errorMessage == null) {
          ref
              .read(uiMessageProvider.notifier)
              .show('Scan and processing completed.');
        }

        state = state.copyWith(
          isScanning: false,
          isCancelling: false,
          missingReport: !state.isCancelling && state.errorMessage == null
              ? missingReport
              : null,
        );
        ref.invalidate(libraryPagingProvider);
        ref.read(librarySearchProvider.notifier).search();
        ref.invalidate(songsStreamProvider);
      },
    );
  }

  void cancelScan() {
    if (state.isScanning && !state.isCancelling) {
      state = state.copyWith(isCancelling: true);
    }
  }
}
