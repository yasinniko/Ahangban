import 'package:app/application/backup_database_use_case.dart';
import 'package:app/application/export_logs_use_case.dart';
import 'package:app/application/restore_database_use_case.dart';
import 'package:app/data/network/api_rate_limiter.dart';
import 'package:app/data/settings/job_concurrency_controller.dart';
import 'package:app/di/service_locator.dart';
import 'package:app/domain/entities/app_settings.dart';
import 'package:app/domain/repositories/i_settings_repository.dart';
import 'package:app/presentation/core/failure_mapper.dart';
import 'package:app/presentation/core/ui_message.dart';
import 'package:app/presentation/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:app/presentation/localization/app_localizations.dart';

final settingsRepositoryProvider = Provider<ISettingsRepository>(
  (ref) => getIt<ISettingsRepository>(),
);

final jobConcurrencyControllerProvider = Provider<JobConcurrencyController>(
  (ref) => getIt<JobConcurrencyController>(),
);

final apiRateLimiterProvider = Provider<ApiRateLimiter>(
  (ref) => getIt<ApiRateLimiter>(),
);

final backupDatabaseUseCaseProvider = Provider<BackupDatabaseUseCase>(
  (ref) => getIt<BackupDatabaseUseCase>(),
);

final restoreDatabaseUseCaseProvider = Provider<RestoreDatabaseUseCase>(
  (ref) => getIt<RestoreDatabaseUseCase>(),
);

final exportLogsUseCaseProvider = Provider<ExportLogsUseCase>(
  (ref) => getIt<ExportLogsUseCase>(),
);

/// Single source of truth for Settings UI — widgets only talk to this notifier.
final settingsProvider =
    NotifierProvider<SettingsNotifier, AsyncValue<AppSettings>>(
      SettingsNotifier.new,
    );

final localeProvider = NotifierProvider<LocaleController, String>(
  LocaleController.new,
);

class LocaleController extends Notifier<String> {
  @override
  String build() => 'system';

  void setLocale(String locale) => state = locale;
}

class SettingsNotifier extends Notifier<AsyncValue<AppSettings>> {
  @override
  AsyncValue<AppSettings> build() {
    final sub = ref
        .watch(settingsRepositoryProvider)
        .watch()
        .listen(
          (settings) {
            _applyRuntimeEffects(settings);
            state = AsyncData(settings);
          },
          onError: (Object error, StackTrace stack) {
            state = AsyncError(error, stack);
          },
        );
    ref.onDispose(sub.cancel);
    Future.microtask(_load);
    return const AsyncLoading();
  }

  ISettingsRepository get _repo => ref.read(settingsRepositoryProvider);
  UiMessageController get _messages => ref.read(uiMessageProvider.notifier);

  Future<void> _load() async {
    final result = await _repo.load().run();
    result.match(
      (failure) {
        state = AsyncError(failure, StackTrace.current);
        _messages.show(FailureMapper.toUserMessage(failure), isError: true);
      },
      (settings) {
        _applyRuntimeEffects(settings);
        state = AsyncData(settings);
      },
    );
  }

  /// Writes settings and pushes live effects into executor / rate limiter / theme.
  Future<void> update(
    AppSettings Function(AppSettings current) transform,
  ) async {
    final current = state.asData?.value ?? AppSettings.defaults;
    final draft = transform(current);
    final next = draft.copyWith(
      parallelWorkerCount: draft.clampedParallelWorkers,
    );
    // Optimistic runtime apply so JobExecutor sees the new limit immediately.
    _applyRuntimeEffects(next);
    state = AsyncData(next);

    final result = await _repo.save(next).run();
    result.match(
      (failure) {
        _messages.show(FailureMapper.toUserMessage(failure), isError: true);
        state = AsyncData(current);
        _applyRuntimeEffects(current);
      },
      (saved) {
        state = AsyncData(saved);
        _messages.show('Settings saved');
      },
    );
  }

  Future<void> setThemeMode(String mode) =>
      update((s) => s.copyWith(themeMode: mode));

  Future<void> setLocale(String locale) =>
      update((s) => s.copyWith(locale: locale));

  Future<void> setParallelWorkers(int count) =>
      update((s) => s.copyWith(parallelWorkerCount: count.clamp(1, 8)));

  Future<void> setMusicBrainzIntervalMs(int ms) =>
      update((s) => s.copyWith(musicBrainzMinIntervalMs: ms.clamp(100, 10000)));

  Future<void> setAcoustIdIntervalMs(int ms) =>
      update((s) => s.copyWith(acoustIdMinIntervalMs: ms.clamp(50, 10000)));

  Future<void> setDefaultFileNameTemplate(String template) =>
      update((s) => s.copyWith(defaultFileNameTemplate: template));

  Future<void> setDefaultRenameOnlyTemplate(String template) =>
      update((s) => s.copyWith(defaultRenameOnlyTemplate: template));

  Future<void> setAcoustIdApiKey(String key) =>
      update((s) => s.copyWith(acoustIdApiKey: key.trim()));

  Future<void> setLibraryPath(String path) =>
      update((s) => s.copyWith(libraryPath: path.trim()));

  void _applyRuntimeEffects(AppSettings settings) {
    ref
        .read(jobConcurrencyControllerProvider)
        .setParallelWorkers(settings.clampedParallelWorkers);
    ref
        .read(apiRateLimiterProvider)
        .configure(
          musicBrainzMinIntervalMs: settings.musicBrainzMinIntervalMs,
          acoustIdMinIntervalMs: settings.acoustIdMinIntervalMs,
        );
    ref
        .read(themeModeProvider.notifier)
        .setMode(_parseTheme(settings.themeMode));
    ref
        .read(localeProvider.notifier)
        .setLocale(AppLocalizations.normalizeLocale(settings.locale));
  }

  ThemeMode _parseTheme(String mode) {
    return switch (mode) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }
}
