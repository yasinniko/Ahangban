/// Persisted application preferences (Phase 10).
class AppSettings {
  const AppSettings({
    this.locale = 'system',
    this.themeMode = 'system',
    this.parallelWorkerCount = 2,
    this.musicBrainzMinIntervalMs = 1100,
    this.acoustIdMinIntervalMs = 250,
    this.defaultFileNameTemplate = '%track% - %title%',
    this.defaultRenameOnlyTemplate = '%artist% - %title%',
    this.acoustIdApiKey = '',
    this.libraryPath = '',
  });

  /// `system` | `light` | `dark`
  final String themeMode;

  /// `system` | `en` | `fa`.
  final String locale;

  /// Concurrent job workers (1–8).
  final int parallelWorkerCount;

  /// Minimum spacing between MusicBrainz HTTP calls.
  final int musicBrainzMinIntervalMs;

  /// Minimum spacing between AcoustID HTTP calls.
  final int acoustIdMinIntervalMs;

  /// Default organize path/file template.
  final String defaultFileNameTemplate;

  /// Default rename-only template.
  final String defaultRenameOnlyTemplate;

  /// Local AcoustID client API key.
  final String acoustIdApiKey;

  /// Primary music library folder path.
  final String libraryPath;

  static const defaults = AppSettings();

  AppSettings copyWith({
    String? locale,
    String? themeMode,
    int? parallelWorkerCount,
    int? musicBrainzMinIntervalMs,
    int? acoustIdMinIntervalMs,
    String? defaultFileNameTemplate,
    String? defaultRenameOnlyTemplate,
    String? acoustIdApiKey,
    String? libraryPath,
  }) {
    return AppSettings(
      locale: locale ?? this.locale,
      themeMode: themeMode ?? this.themeMode,
      parallelWorkerCount: parallelWorkerCount ?? this.parallelWorkerCount,
      musicBrainzMinIntervalMs:
          musicBrainzMinIntervalMs ?? this.musicBrainzMinIntervalMs,
      acoustIdMinIntervalMs:
          acoustIdMinIntervalMs ?? this.acoustIdMinIntervalMs,
      defaultFileNameTemplate:
          defaultFileNameTemplate ?? this.defaultFileNameTemplate,
      defaultRenameOnlyTemplate:
          defaultRenameOnlyTemplate ?? this.defaultRenameOnlyTemplate,
      acoustIdApiKey: acoustIdApiKey ?? this.acoustIdApiKey,
      libraryPath: libraryPath ?? this.libraryPath,
    );
  }

  /// Clamps worker count into the supported range.
  int get clampedParallelWorkers => parallelWorkerCount.clamp(1, 8).toInt();
}
