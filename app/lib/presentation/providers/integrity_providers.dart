import 'dart:convert';
import 'dart:io';

import 'package:app/application/detect_duplicates_use_case.dart';
import 'package:app/application/enqueue_integrity_jobs_use_case.dart';
import 'package:app/application/handle_corrupted_file_use_case.dart';
import 'package:app/application/resolve_duplicates_use_case.dart';
import 'package:app/application/route_unknown_songs_use_case.dart';
import 'package:app/core/errors/app_failure.dart';
import 'package:app/di/service_locator.dart';
import 'package:app/domain/dtos/preview_result.dart';
import 'package:app/domain/entities/audio_analysis.dart';
import 'package:app/domain/entities/corrupted_file_log.dart';
import 'package:app/domain/entities/duplicate_group.dart';
import 'package:app/domain/entities/song.dart';
import 'package:app/domain/repositories/i_integrity_repository.dart';
import 'package:app/presentation/core/failure_mapper.dart';
import 'package:app/presentation/core/ui_message.dart';
import 'package:app/presentation/providers/app_providers.dart';
import 'package:app/presentation/providers/organization_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

final integrityRepositoryProvider = Provider<IIntegrityRepository>(
  (ref) => getIt<IIntegrityRepository>(),
);

final enqueueIntegrityJobsUseCaseProvider =
    Provider<EnqueueIntegrityJobsUseCase>(
      (ref) => getIt<EnqueueIntegrityJobsUseCase>(),
    );

final detectDuplicatesUseCaseProvider = Provider<DetectDuplicatesUseCase>(
  (ref) => getIt<DetectDuplicatesUseCase>(),
);

final resolveDuplicatesUseCaseProvider = Provider<ResolveDuplicatesUseCase>(
  (ref) => getIt<ResolveDuplicatesUseCase>(),
);

final handleCorruptedFileUseCaseProvider = Provider<HandleCorruptedFileUseCase>(
  (ref) => getIt<HandleCorruptedFileUseCase>(),
);

final routeUnknownSongsUseCaseProvider = Provider<RouteUnknownSongsUseCase>(
  (ref) => getIt<RouteUnknownSongsUseCase>(),
);

/// Snapshot of one duplicate member for side-by-side diffs (precomputed).
class DuplicateMemberView {
  const DuplicateMemberView({
    required this.songId,
    required this.filePath,
    required this.title,
    required this.qualityScore,
    required this.isRecommended,
    required this.isUserKeep,
    this.format,
    this.bitrateKbps,
    this.isLossless = false,
    this.durationMs,
    this.metadataScore = 0,
  });

  final String songId;
  final String filePath;
  final String title;
  final double qualityScore;
  final bool isRecommended;
  final bool isUserKeep;
  final String? format;
  final int? bitrateKbps;
  final bool isLossless;
  final int? durationMs;
  final int metadataScore;
}

class DuplicateGroupView {
  const DuplicateGroupView({
    required this.group,
    required this.members,
    required this.keepSongId,
  });

  final DuplicateGroup group;
  final List<DuplicateMemberView> members;
  final String keepSongId;
}

class IntegrityUiState {
  const IntegrityUiState({
    this.groups = const [],
    this.corrupted = const [],
    this.unknownPreview,
    this.songById = const {},
    this.analysisBySongId = const {},
    this.expandedGroupId,
    this.keepOverrides = const {},
    this.isLoading = false,
    this.isResolving = false,
    this.libraryRoot = '',
    this.errorMessage,
    this.lastExportPath,
  });

  final List<DuplicateGroupView> groups;
  final List<CorruptedFileLog> corrupted;
  final PreviewResult? unknownPreview;
  final Map<String, Song> songById;
  final Map<String, AudioAnalysis> analysisBySongId;
  final String? expandedGroupId;

  /// User overrides of system recommended keep (groupId → songId).
  final Map<String, String> keepOverrides;
  final bool isLoading;
  final bool isResolving;
  final String libraryRoot;
  final String? errorMessage;
  final String? lastExportPath;

  IntegrityUiState copyWith({
    List<DuplicateGroupView>? groups,
    List<CorruptedFileLog>? corrupted,
    PreviewResult? unknownPreview,
    Map<String, Song>? songById,
    Map<String, AudioAnalysis>? analysisBySongId,
    String? expandedGroupId,
    Map<String, String>? keepOverrides,
    bool? isLoading,
    bool? isResolving,
    String? libraryRoot,
    String? errorMessage,
    String? lastExportPath,
    bool clearExpanded = false,
    bool clearError = false,
    bool clearUnknown = false,
    bool clearExport = false,
  }) {
    return IntegrityUiState(
      groups: groups ?? this.groups,
      corrupted: corrupted ?? this.corrupted,
      unknownPreview: clearUnknown
          ? null
          : (unknownPreview ?? this.unknownPreview),
      songById: songById ?? this.songById,
      analysisBySongId: analysisBySongId ?? this.analysisBySongId,
      expandedGroupId: clearExpanded
          ? null
          : (expandedGroupId ?? this.expandedGroupId),
      keepOverrides: keepOverrides ?? this.keepOverrides,
      isLoading: isLoading ?? this.isLoading,
      isResolving: isResolving ?? this.isResolving,
      libraryRoot: libraryRoot ?? this.libraryRoot,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      lastExportPath: clearExport
          ? null
          : (lastExportPath ?? this.lastExportPath),
    );
  }
}

final integrityUiProvider =
    NotifierProvider<IntegrityUiController, IntegrityUiState>(
      IntegrityUiController.new,
    );

/// Loads integrity data and dispatches resolve/quarantine jobs — no widget logic.
class IntegrityUiController extends Notifier<IntegrityUiState> {
  @override
  IntegrityUiState build() => const IntegrityUiState();

  IIntegrityRepository get _integrity => ref.read(integrityRepositoryProvider);

  void setLibraryRoot(String value) {
    state = state.copyWith(libraryRoot: value, clearUnknown: true);
  }

  void toggleExpanded(String groupId) {
    state = state.copyWith(
      expandedGroupId: state.expandedGroupId == groupId ? null : groupId,
      clearExpanded: state.expandedGroupId == groupId,
    );
  }

  void overrideKeep({required String groupId, required String songId}) {
    final next = Map<String, String>.from(state.keepOverrides)
      ..[groupId] = songId;
    state = state.copyWith(
      keepOverrides: next,
      groups: [
        for (final g in state.groups)
          g.group.id == groupId
              ? DuplicateGroupView(
                  group: g.group,
                  keepSongId: songId,
                  members: [
                    for (final m in g.members)
                      DuplicateMemberView(
                        songId: m.songId,
                        filePath: m.filePath,
                        title: m.title,
                        qualityScore: m.qualityScore,
                        isRecommended: m.isRecommended,
                        isUserKeep: m.songId == songId,
                        format: m.format,
                        bitrateKbps: m.bitrateKbps,
                        isLossless: m.isLossless,
                        durationMs: m.durationMs,
                        metadataScore: m.metadataScore,
                      ),
                  ],
                )
              : g,
      ],
    );
  }

  Future<void> refresh() async {
    state = state.copyWith(isLoading: true, clearError: true);
    final songsResult = await ref
        .read(musicLibraryRepositoryProvider)
        .listSongs(limit: 5000, offset: 0)
        .run();
    final songs = songsResult.fold<List<Song>>((_) => const [], (s) => s);
    final songById = {for (final s in songs) s.id: s};

    final analysesResult = await _integrity.listAnalyses(limit: 5000).run();
    final analyses = analysesResult.fold<List<AudioAnalysis>>(
      (_) => const [],
      (a) => a,
    );
    final analysisBySongId = {for (final a in analyses) a.songId: a};

    final groupsResult = await _integrity
        .listDuplicateGroups(limit: 5000)
        .run();
    final corruptedResult = await _integrity
        .listCorruptedFiles(limit: 5000)
        .run();

    final failure =
        groupsResult.fold<AppFailure?>((f) => f, (_) => null) ??
        corruptedResult.fold<AppFailure?>((f) => f, (_) => null);
    if (failure != null) {
      final message = FailureMapper.toUserMessage(failure);
      state = state.copyWith(isLoading: false, errorMessage: message);
      ref.read(uiMessageProvider.notifier).show(message, isError: true);
      return;
    }

    final rawGroups = groupsResult.getOrElse(
      (l) => throw StateError(l.message),
    );
    final corrupted = corruptedResult.getOrElse(
      (l) => throw StateError(l.message),
    );

    final views = [
      for (final g in rawGroups)
        _toGroupView(
          g,
          songById: songById,
          analysisBySongId: analysisBySongId,
          keepOverride: state.keepOverrides[g.id],
        ),
    ];

    state = state.copyWith(
      isLoading: false,
      groups: views,
      corrupted: corrupted,
      songById: songById,
      analysisBySongId: analysisBySongId,
      clearError: true,
    );
  }

  Future<void> runDuplicateDetection() async {
    final enqueued = await ref
        .read(enqueueIntegrityJobsUseCaseProvider)
        .enqueueDuplicateDetection()
        .run();
    enqueued.match(
      (failure) => ref
          .read(uiMessageProvider.notifier)
          .show(FailureMapper.toUserMessage(failure), isError: true),
      (job) {
        ref
            .read(uiMessageProvider.notifier)
            .show('Duplicate detection job ${job.id.substring(0, 8)}… queued');
        // Best-effort process so UI can refresh soon.
        ref.read(jobExecutorProvider).processPending(limit: 8).run().then((_) {
          refresh();
        });
      },
    );
  }

  Future<void> resolveGroup(String groupId) async {
    final view = state.groups.where((g) => g.group.id == groupId);
    if (view.isEmpty) {
      return;
    }
    final groupView = view.first;
    state = state.copyWith(isResolving: true);
    final result = await ref
        .read(resolveDuplicatesUseCaseProvider)
        .resolveGroup(group: groupView.group, keepSongId: groupView.keepSongId)
        .run();
    result.match(
      (failure) {
        state = state.copyWith(isResolving: false);
        ref
            .read(uiMessageProvider.notifier)
            .show(FailureMapper.toUserMessage(failure), isError: true);
      },
      (count) {
        state = state.copyWith(isResolving: false);
        ref
            .read(uiMessageProvider.notifier)
            .show('Queued $count quarantine job(s). Processing…');
        ref.read(jobExecutorProvider).processPending(limit: 64).run().then((_) {
          refresh();
        });
      },
    );
  }

  Future<void> autoResolveAll() async {
    state = state.copyWith(isResolving: true);
    final groups = [
      for (final g in state.groups)
        g.group.copyWith(recommendedSongId: g.keepSongId),
    ];
    final result = await ref
        .read(resolveDuplicatesUseCaseProvider)
        .autoResolveAll(groups)
        .run();
    result.match(
      (failure) {
        state = state.copyWith(isResolving: false);
        ref
            .read(uiMessageProvider.notifier)
            .show(FailureMapper.toUserMessage(failure), isError: true);
      },
      (count) {
        state = state.copyWith(isResolving: false);
        ref
            .read(uiMessageProvider.notifier)
            .show('Auto-resolve queued $count quarantine job(s).');
        ref.read(jobExecutorProvider).processPending(limit: 128).run().then((
          _,
        ) {
          refresh();
        });
      },
    );
  }

  Future<void> ignoreCorrupted(CorruptedFileLog log) async {
    final result = await ref
        .read(handleCorruptedFileUseCaseProvider)
        .ignore(log)
        .run();
    result.match(
      (failure) => ref
          .read(uiMessageProvider.notifier)
          .show(FailureMapper.toUserMessage(failure), isError: true),
      (_) => refresh(),
    );
  }

  Future<void> deleteCorrupted(CorruptedFileLog log) async {
    final file = File(log.filePath);
    if (!file.existsSync()) {
      ref
          .read(uiMessageProvider.notifier)
          .show(
            'File no longer exists on disk: ${p.basename(log.filePath)}',
            isError: true,
          );
      await ref.read(handleCorruptedFileUseCaseProvider).ignore(log).run();
      refresh();
      return;
    }

    final result = await ref
        .read(handleCorruptedFileUseCaseProvider)
        .delete(log)
        .run();
    result.match(
      (failure) => ref
          .read(uiMessageProvider.notifier)
          .show(FailureMapper.toUserMessage(failure), isError: true),
      (_) {
        ref.read(uiMessageProvider.notifier).show('Quarantine job queued');
        ref.read(jobExecutorProvider).processPending(limit: 8).run().then((_) {
          refresh();
        });
      },
    );
  }

  Future<void> attemptRepair(CorruptedFileLog log) async {
    final result = await ref
        .read(handleCorruptedFileUseCaseProvider)
        .attemptRepair(log)
        .run();
    result.match(
      (failure) => ref
          .read(uiMessageProvider.notifier)
          .show(FailureMapper.toUserMessage(failure), isError: true),
      (_) {},
    );
  }

  Future<void> previewUnknown() async {
    final songs = state.songById.values.toList(growable: false);
    if (songs.isEmpty) {
      await refresh();
    }
    final loaded = state.songById.values.toList(growable: false);
    final result = ref.read(routeUnknownSongsUseCaseProvider)(
      songs: loaded,
      libraryRoot: state.libraryRoot.trim().isEmpty
          ? (loaded.isEmpty ? '' : p.dirname(loaded.first.filePath))
          : state.libraryRoot.trim(),
    );
    result.match(
      (failure) => ref
          .read(uiMessageProvider.notifier)
          .show(FailureMapper.toUserMessage(failure), isError: true),
      (preview) => state = state.copyWith(unknownPreview: preview),
    );
  }

  Future<void> applyUnknownMoves() async {
    final preview = state.unknownPreview;
    if (preview == null || preview.changes.isEmpty) {
      return;
    }
    final result = await ref
        .read(applyOrganizationUseCaseProvider)(preview: preview)
        .run();
    result.match(
      (failure) => ref
          .read(uiMessageProvider.notifier)
          .show(FailureMapper.toUserMessage(failure), isError: true),
      (applyResult) {
        ref
            .read(uiMessageProvider.notifier)
            .show('Moved ${applyResult.appliedCount} unknown track(s)');
        state = state.copyWith(clearUnknown: true);
        refresh();
      },
    );
  }

  Future<void> exportUnknownList({required bool asJson}) async {
    final preview = state.unknownPreview;
    if (preview == null || preview.changes.isEmpty) {
      ref
          .read(uiMessageProvider.notifier)
          .show(
            'Nothing to export — preview unknown songs first.',
            isError: true,
          );
      return;
    }
    try {
      final dir = await getTemporaryDirectory();
      final file = File(
        p.join(
          dir.path,
          asJson ? 'ahangban_unknown.json' : 'ahangban_unknown.csv',
        ),
      );
      if (asJson) {
        final payload = [
          for (final c in preview.changes)
            {
              'songId': c.songId,
              'currentPath': c.currentPath,
              'proposedPath': c.proposedPath,
            },
        ];
        await file.writeAsString(
          const JsonEncoder.withIndent('  ').convert(payload),
        );
      } else {
        final buf = StringBuffer('songId,currentPath,proposedPath\n');
        for (final c in preview.changes) {
          buf.writeln('"${c.songId}","${c.currentPath}","${c.proposedPath}"');
        }
        await file.writeAsString(buf.toString());
      }
      state = state.copyWith(lastExportPath: file.path);
      ref.read(uiMessageProvider.notifier).show('Exported to ${file.path}');
    } catch (error) {
      ref
          .read(uiMessageProvider.notifier)
          .show('Export failed: $error', isError: true);
    }
  }

  DuplicateGroupView _toGroupView(
    DuplicateGroup group, {
    required Map<String, Song> songById,
    required Map<String, AudioAnalysis> analysisBySongId,
    String? keepOverride,
  }) {
    final keep =
        keepOverride ??
        group.recommendedSongId ??
        (group.members.isEmpty ? '' : group.members.first.songId);
    return DuplicateGroupView(
      group: group,
      keepSongId: keep,
      members: [
        for (final m in group.members)
          () {
            final song = songById[m.songId];
            final analysis = analysisBySongId[m.songId];
            return DuplicateMemberView(
              songId: m.songId,
              filePath: song?.filePath ?? m.songId,
              title: song?.title ?? m.songId,
              qualityScore: m.qualityScore,
              isRecommended: m.isRecommended,
              isUserKeep: m.songId == keep,
              format: analysis?.format,
              bitrateKbps: analysis?.bitrateKbps,
              isLossless: analysis?.isLossless ?? false,
              durationMs: analysis?.durationMs ?? song?.durationMs,
              metadataScore: _metadataScore(song),
            );
          }(),
      ],
    );
  }

  int _metadataScore(Song? song) {
    if (song == null) return 0;
    var n = 0;
    if (song.title.trim().isNotEmpty) n++;
    if ((song.artistName ?? '').trim().isNotEmpty) n++;
    if ((song.albumTitle ?? '').trim().isNotEmpty) n++;
    if (song.year != null) n++;
    if (song.trackNumber != null) n++;
    if ((song.genre ?? '').trim().isNotEmpty) n++;
    return n;
  }
}

// ApplyOrganizationUseCase is provided by organization_providers.dart
