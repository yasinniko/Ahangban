import 'package:app/application/apply_organization_use_case.dart';
import 'package:app/application/preview_organization_use_case.dart';
import 'package:app/di/service_locator.dart';
import 'package:app/domain/dtos/preview_result.dart';
import 'package:app/domain/entities/job.dart';
import 'package:app/domain/services/rename_template_engine.dart';
import 'package:app/presentation/core/failure_mapper.dart';
import 'package:app/presentation/core/ui_message.dart';
import 'package:app/presentation/providers/app_providers.dart';
import 'package:app/presentation/providers/settings_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Visual lifecycle for the Organize → Preview flow (presentation only).
enum OrganizationReviewPhase {
  /// Editing template / library root; no preview yet.
  editing,
  /// Dry-run ready for user review.
  pendingReview,
  /// Apply in progress.
  applying,
  /// Apply finished successfully.
  completed,
}

class OrganizationUiState {
  const OrganizationUiState({
    this.fileNameTemplate = '%track% - %title%',
    this.libraryRoot = '',
    this.renameOnly = false,
    this.renameOnlyTemplate = '%artist% - %title%',
    this.preview,
    this.phase = OrganizationReviewPhase.editing,
    this.errorMessage,
    this.lastApplyResult,
  });

  final String fileNameTemplate;
  final String libraryRoot;
  final bool renameOnly;
  final String renameOnlyTemplate;
  final PreviewResult? preview;
  final OrganizationReviewPhase phase;
  final String? errorMessage;
  final ApplyOrganizationResult? lastApplyResult;

  int get changeCount =>
      preview?.changes.where((c) => c.willChange).length ?? 0;

  OrganizationUiState copyWith({
    String? fileNameTemplate,
    String? libraryRoot,
    bool? renameOnly,
    String? renameOnlyTemplate,
    PreviewResult? preview,
    OrganizationReviewPhase? phase,
    String? errorMessage,
    ApplyOrganizationResult? lastApplyResult,
    bool clearPreview = false,
    bool clearError = false,
    bool clearApplyResult = false,
  }) {
    return OrganizationUiState(
      fileNameTemplate: fileNameTemplate ?? this.fileNameTemplate,
      libraryRoot: libraryRoot ?? this.libraryRoot,
      renameOnly: renameOnly ?? this.renameOnly,
      renameOnlyTemplate: renameOnlyTemplate ?? this.renameOnlyTemplate,
      preview: clearPreview ? null : (preview ?? this.preview),
      phase: phase ?? this.phase,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      lastApplyResult: clearApplyResult
          ? null
          : (lastApplyResult ?? this.lastApplyResult),
    );
  }
}

final previewOrganizationUseCaseProvider =
    Provider<PreviewOrganizationUseCase>(
  (ref) => getIt<PreviewOrganizationUseCase>(),
);

final applyOrganizationUseCaseProvider = Provider<ApplyOrganizationUseCase>(
  (ref) => getIt<ApplyOrganizationUseCase>(),
);

final organizationUiProvider =
    NotifierProvider<OrganizationUiController, OrganizationUiState>(
  OrganizationUiController.new,
);

/// Holds template + dry-run/apply state. Diff math stays in use cases.
class OrganizationUiController extends Notifier<OrganizationUiState> {
  @override
  OrganizationUiState build() {
    // Seed defaults once from persisted settings without resetting edits.
    ref.listen(settingsProvider, (previous, next) {
      final settings = next.asData?.value;
      if (settings == null) {
        return;
      }
      final wasLoading = previous?.asData?.value == null;
      if (!wasLoading) {
        return;
      }
      state = state.copyWith(
        fileNameTemplate: settings.defaultFileNameTemplate,
        renameOnlyTemplate: settings.defaultRenameOnlyTemplate,
      );
    });
    return const OrganizationUiState();
  }

  void setFileNameTemplate(String value) {
    state = state.copyWith(
      fileNameTemplate: value,
      phase: OrganizationReviewPhase.editing,
      clearPreview: true,
      clearError: true,
    );
  }

  void setRenameOnlyTemplate(String value) {
    state = state.copyWith(
      renameOnlyTemplate: value,
      phase: OrganizationReviewPhase.editing,
      clearPreview: true,
      clearError: true,
    );
  }

  void setLibraryRoot(String value) {
    state = state.copyWith(
      libraryRoot: value,
      phase: OrganizationReviewPhase.editing,
      clearPreview: true,
      clearError: true,
    );
  }

  void setRenameOnly(bool value) {
    state = state.copyWith(
      renameOnly: value,
      phase: OrganizationReviewPhase.editing,
      clearPreview: true,
      clearError: true,
    );
  }

  /// Inserts a supported token at [cursor] in the active template.
  void insertToken(
    String token, {
    required int cursor,
    required bool renameOnly,
  }) {
    if (!RenameTemplateEngine.supportedTokens.contains(token)) {
      return;
    }
    final current =
        renameOnly ? state.renameOnlyTemplate : state.fileNameTemplate;
    final safeCursor = cursor.clamp(0, current.length);
    final next = current.substring(0, safeCursor) +
        token +
        current.substring(safeCursor);
    if (renameOnly) {
      setRenameOnlyTemplate(next);
    } else {
      setFileNameTemplate(next);
    }
  }

  /// Builds a zero-I/O [PreviewResult] for the current library page songs.
  Future<bool> generatePreview() async {
    final songs = ref.read(libraryPagingProvider).songs;
    if (songs.isEmpty) {
      // Attempt a lazy load so Organize works before visiting Library.
      await ref.read(libraryPagingProvider.notifier).loadInitial();
    }
    final loadedSongs = ref.read(libraryPagingProvider).songs;
    if (loadedSongs.isEmpty) {
      state = state.copyWith(
        errorMessage: 'Library is empty. Scan songs before previewing.',
        phase: OrganizationReviewPhase.editing,
      );
      ref.read(uiMessageProvider.notifier).show(
            state.errorMessage!,
            isError: true,
          );
      return false;
    }

    if (!state.renameOnly && state.libraryRoot.trim().isEmpty) {
      state = state.copyWith(
        errorMessage: 'Set a library root folder for organization.',
        phase: OrganizationReviewPhase.editing,
      );
      ref.read(uiMessageProvider.notifier).show(
            state.errorMessage!,
            isError: true,
          );
      return false;
    }

    final result = ref.read(previewOrganizationUseCaseProvider)(
      songs: loadedSongs,
      libraryRoot: state.libraryRoot.trim(),
      fileNameTemplate: state.fileNameTemplate,
      renameOnlyTemplate: state.renameOnly ? state.renameOnlyTemplate : null,
    );

    return result.match(
      (failure) {
        final message = FailureMapper.toUserMessage(failure);
        state = state.copyWith(
          errorMessage: message,
          phase: OrganizationReviewPhase.editing,
          clearPreview: true,
        );
        ref.read(uiMessageProvider.notifier).show(message, isError: true);
        return false;
      },
      (preview) {
        state = state.copyWith(
          preview: preview,
          phase: OrganizationReviewPhase.pendingReview,
          clearError: true,
          clearApplyResult: true,
        );
        return true;
      },
    );
  }

  Future<bool> applyPreview() async {
    final preview = state.preview;
    if (preview == null ||
        state.phase != OrganizationReviewPhase.pendingReview) {
      return false;
    }

    state = state.copyWith(
      phase: OrganizationReviewPhase.applying,
      clearError: true,
    );

    final result = await ref
        .read(applyOrganizationUseCaseProvider)(preview: preview)
        .run();

    return result.match(
      (failure) {
        final message = FailureMapper.toUserMessage(failure);
        state = state.copyWith(
          phase: OrganizationReviewPhase.pendingReview,
          errorMessage: message,
        );
        ref.read(uiMessageProvider.notifier).show(message, isError: true);
        return false;
      },
      (applyResult) {
        state = state.copyWith(
          phase: OrganizationReviewPhase.completed,
          lastApplyResult: applyResult,
          preview: preview.copyWith(isDryRun: false),
          clearError: true,
        );
        ref.read(uiMessageProvider.notifier).show(
              'Applied ${applyResult.appliedCount} change(s). '
              'Undo jobs are ready in Operations Queue.',
            );
        return true;
      },
    );
  }

  void resetToEditing() {
    state = state.copyWith(
      phase: OrganizationReviewPhase.editing,
      clearPreview: true,
      clearApplyResult: true,
      clearError: true,
    );
  }
}

/// Filters jobs useful for organization history / undo.
final organizationJobsProvider = Provider<AsyncValue<List<Job>>>((ref) {
  return ref.watch(jobsStreamProvider).whenData((jobs) {
    return jobs
        .where(
          (job) =>
              job.type == JobType.undo ||
              job.type == JobType.fileOrganize ||
              job.type == JobType.tagWrite,
        )
        .toList(growable: false);
  });
});
