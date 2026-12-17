import 'package:app/core/errors/app_failure.dart';
import 'package:app/core/logging/app_logger.dart';
import 'package:app/db/app_database.dart';
import 'package:app/domain/entities/app_settings.dart';
import 'package:app/domain/repositories/i_settings_repository.dart';
import 'package:drift/drift.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

/// Settings keys stored in [AppMetas].
abstract final class SettingsKeys {
  static const locale = 'settings.locale';
  static const themeMode = 'settings.themeMode';
  static const parallelWorkers = 'settings.parallelWorkerCount';
  static const musicBrainzInterval = 'settings.musicBrainzMinIntervalMs';
  static const acoustIdInterval = 'settings.acoustIdMinIntervalMs';
  static const fileNameTemplate = 'settings.defaultFileNameTemplate';
  static const renameOnlyTemplate = 'settings.defaultRenameOnlyTemplate';
  static const acoustIdApiKey = 'settings.acoustIdApiKey';
  static const libraryPath = 'settings.libraryPath';

  static const all = <String>{
    locale,
    themeMode,
    parallelWorkers,
    musicBrainzInterval,
    acoustIdInterval,
    fileNameTemplate,
    renameOnlyTemplate,
    acoustIdApiKey,
    libraryPath,
  };
}

@LazySingleton(as: ISettingsRepository)
class DriftSettingsRepository implements ISettingsRepository {
  DriftSettingsRepository(this._db, this._logger);

  final AppDatabase _db;
  final AppLogger _logger;

  @override
  AppTask<AppSettings> load() {
    return TaskEither.tryCatch(() async => _readSettings(), _mapError);
  }

  @override
  AppTask<AppSettings> save(AppSettings settings) {
    return TaskEither.tryCatch(() async {
      final clamped = settings.copyWith(
        parallelWorkerCount: settings.clampedParallelWorkers,
      );
      await _upsert(SettingsKeys.themeMode, clamped.themeMode);
      await _upsert(SettingsKeys.locale, clamped.locale);
      await _upsert(
        SettingsKeys.parallelWorkers,
        '${clamped.parallelWorkerCount}',
      );
      await _upsert(
        SettingsKeys.musicBrainzInterval,
        '${clamped.musicBrainzMinIntervalMs}',
      );
      await _upsert(
        SettingsKeys.acoustIdInterval,
        '${clamped.acoustIdMinIntervalMs}',
      );
      await _upsert(
        SettingsKeys.fileNameTemplate,
        clamped.defaultFileNameTemplate,
      );
      await _upsert(
        SettingsKeys.renameOnlyTemplate,
        clamped.defaultRenameOnlyTemplate,
      );
      await _upsert(SettingsKeys.acoustIdApiKey, clamped.acoustIdApiKey);
      await _upsert(SettingsKeys.libraryPath, clamped.libraryPath);
      _logger.debug('Settings saved (workers=${clamped.parallelWorkerCount})');
      return clamped;
    }, _mapError);
  }

  @override
  Stream<AppSettings> watch() {
    return (_db.select(_db.appMetas)
          ..where((t) => t.key.isIn(SettingsKeys.all.toList())))
        .watch()
        .asyncMap((_) => _readSettings());
  }

  Future<AppSettings> _readSettings() async {
    final rows = await (_db.select(
      _db.appMetas,
    )..where((t) => t.key.isIn(SettingsKeys.all.toList()))).get();
    final map = {for (final row in rows) row.key: row.value};
    final defaults = AppSettings.defaults;
    return AppSettings(
      locale: map[SettingsKeys.locale] ?? defaults.locale,
      themeMode: map[SettingsKeys.themeMode] ?? defaults.themeMode,
      parallelWorkerCount:
          int.tryParse(map[SettingsKeys.parallelWorkers] ?? '') ??
          defaults.parallelWorkerCount,
      musicBrainzMinIntervalMs:
          int.tryParse(map[SettingsKeys.musicBrainzInterval] ?? '') ??
          defaults.musicBrainzMinIntervalMs,
      acoustIdMinIntervalMs:
          int.tryParse(map[SettingsKeys.acoustIdInterval] ?? '') ??
          defaults.acoustIdMinIntervalMs,
      defaultFileNameTemplate:
          map[SettingsKeys.fileNameTemplate] ??
          defaults.defaultFileNameTemplate,
      defaultRenameOnlyTemplate:
          map[SettingsKeys.renameOnlyTemplate] ??
          defaults.defaultRenameOnlyTemplate,
      acoustIdApiKey:
          map[SettingsKeys.acoustIdApiKey] ?? defaults.acoustIdApiKey,
      libraryPath: map[SettingsKeys.libraryPath] ?? defaults.libraryPath,
    );
  }

  Future<void> _upsert(String key, String value) async {
    final existing = await (_db.select(
      _db.appMetas,
    )..where((t) => t.key.equals(key))).getSingleOrNull();
    if (existing == null) {
      await _db
          .into(_db.appMetas)
          .insert(AppMetasCompanion.insert(key: key, value: value));
    } else {
      await (_db.update(_db.appMetas)..where((t) => t.key.equals(key))).write(
        AppMetasCompanion(value: Value(value)),
      );
    }
  }

  AppFailure _mapError(Object error, StackTrace stackTrace) {
    if (error is AppFailure) {
      return error;
    }
    return InfrastructureFailure('Settings persistence failed', cause: error);
  }
}
