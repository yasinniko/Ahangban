/// Persisted application preferences (Phase 10).
class AppSettings {
  const AppSettings({
    this.themeMode = 'system',
    this.parallelWorkerCount = 2,
    this.musicBrainzMinIntervalMs = 1100,
    this.acoustIdMinIntervalMs = 250,
    this.defaultFileNameTemplate = '%track% - %title%',
    this.defaultRenameOnlyTemplate = '%artist% - %title%',
  });

  /// `system` | `light` | `dark`
  final String themeMode;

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

  static const defaults = AppSettings();

  AppSettings copyWith({
    String? themeMode,
    int? parallelWorkerCount,
    int? musicBrainzMinIntervalMs,
    int? acoustIdMinIntervalMs,
    String? defaultFileNameTemplate,
    String? defaultRenameOnlyTemplate,
  }) {
    return AppSettings(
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
    );
  }

  /// Clamps worker count into the supported range.
  int get clampedParallelWorkers =>
      parallelWorkerCount.clamp(1, 8).toInt();
}
