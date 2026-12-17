import 'dart:io';

import 'package:app/core/logging/app_logger.dart';
import 'package:app/db/database_restore.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';
import 'package:path/path.dart' as p;

part 'app_database.g.dart';

/// Key/value store used by Phase 1 bootstrap and later infrastructure.
class AppMetas extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get key => text().unique()();
  TextColumn get value => text()();
}

/// Persistent job queue table (survives crashes and app restarts).
class JobRecords extends Table {
  TextColumn get id => text()();
  TextColumn get type => text()();
  TextColumn get status => text()();
  RealColumn get progress => real().withDefault(const Constant(0.0))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime().nullable()();
  DateTimeColumn get startedAt => dateTime().nullable()();
  DateTimeColumn get completedAt => dateTime().nullable()();
  TextColumn get errorMessage => text().nullable()();

  /// JSON object encoded as text (string map for Phase 3).
  TextColumn get payloadJson => text().withDefault(const Constant('{}'))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Local library songs (foundation for Phase 4 virtualized UI).
class SongRecords extends Table {
  TextColumn get id => text()();
  TextColumn get filePath => text().unique()();
  TextColumn get title => text()();
  TextColumn get albumId => text().nullable()();
  TextColumn get artistId => text().nullable()();
  TextColumn get artistName => text().nullable()();
  TextColumn get albumTitle => text().nullable()();
  IntColumn get trackNumber => integer().nullable()();
  IntColumn get discNumber => integer().nullable()();
  IntColumn get durationMs => integer().nullable()();
  IntColumn get year => integer().nullable()();
  TextColumn get genre => text().nullable()();
  TextColumn get acousticFingerprintId => text().nullable()();
  DateTimeColumn get lastScannedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Offline-first HTTP response cache for provider APIs.
class ProviderResponseCaches extends Table {
  TextColumn get cacheKey => text()();
  TextColumn get providerId => text()();
  TextColumn get requestUrl => text()();
  TextColumn get responseBody => text()();
  IntColumn get statusCode => integer()();
  DateTimeColumn get cachedAt => dateTime()();
  DateTimeColumn get expiresAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {cacheKey};
}

/// Per-song deep analysis (payload hash, fingerprint, quality signals).
class AudioAnalysisRecords extends Table {
  TextColumn get songId => text()();
  TextColumn get audioPayloadSha256 => text().nullable()();
  TextColumn get acousticFingerprint => text().nullable()();
  IntColumn get durationMs => integer().nullable()();
  IntColumn get bitrateKbps => integer().nullable()();
  TextColumn get format => text().nullable()();
  BoolColumn get isLossless => boolean().withDefault(const Constant(false))();
  BoolColumn get isCorrupted => boolean().withDefault(const Constant(false))();
  TextColumn get corruptionReasons => text().withDefault(const Constant(''))();
  DateTimeColumn get analyzedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {songId};
}

/// A set of songs believed to be duplicates of each other.
class DuplicateGroupRecords extends Table {
  TextColumn get id => text()();

  /// Highest-confidence strategy that formed the group.
  TextColumn get matchStrategy => text()();
  TextColumn get recommendedSongId => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Membership of a song inside a [DuplicateGroupRecords] row.
class DuplicateGroupMemberRecords extends Table {
  TextColumn get groupId => text()();
  TextColumn get songId => text()();
  RealColumn get qualityScore => real().withDefault(const Constant(0.0))();
  BoolColumn get isRecommended =>
      boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {groupId, songId};
}

/// Log of files that failed deep audio inspection.
class CorruptedFileRecords extends Table {
  TextColumn get id => text()();
  TextColumn get filePath => text()();
  TextColumn get songId => text().nullable()();
  TextColumn get reasonsJson => text()();
  DateTimeColumn get detectedAt => dateTime()();
  TextColumn get inspectionJson => text().nullable()();
  BoolColumn get ignored => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(
  tables: [
    AppMetas,
    JobRecords,
    SongRecords,
    ProviderResponseCaches,
    AudioAnalysisRecords,
    DuplicateGroupRecords,
    DuplicateGroupMemberRecords,
    CorruptedFileRecords,
  ],
)
@lazySingleton
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  /// Test/override constructor.
  AppDatabase.forTesting(super.executor);

  /// Directory containing the permanent application database file.
  static String get databaseDirectoryPath {
    final env = Platform.environment;
    if (Platform.isWindows) {
      final base = env['APPDATA'] ?? env['LOCALAPPDATA'];
      if (base != null && p.isAbsolute(base)) return p.join(base, 'Ahangban');
    } else if (Platform.isLinux) {
      final data = env['XDG_DATA_HOME'];
      if (data != null && p.isAbsolute(data)) return p.join(data, 'ahangban');
      final home = env['HOME'];
      if (home != null && p.isAbsolute(home)) {
        return p.join(home, '.local', 'share', 'ahangban');
      }
    } else {
      final home = env['HOME'];
      if (home != null && p.isAbsolute(home)) {
        return p.join(home, 'Library', 'Application Support', 'Ahangban');
      }
    }
    throw StateError(
      'The operating system did not provide an application data directory',
    );
  }

  /// Absolute path of the live SQLite file (backup / restore).
  /// Moved from Temp folder to permanent AppData/Ahangban directory.
  static String get databaseFilePath {
    final dir = Directory(databaseDirectoryPath);
    if (!dir.existsSync()) {
      dir.createSync(recursive: true);
    }
    final targetPath = p.join(dir.path, 'ahangban_database.sqlite');
    if (!Directory('$targetPath.restore-pending').existsSync()) {
      final candidates = _legacyDatabasePaths;
      final migrated = migrateOldDatabaseIfNeeded(
        targetPath,
        candidateOldPaths: candidates,
      );
      if (!migrated &&
          !File(targetPath).existsSync() &&
          candidates.any((path) => File(path).existsSync())) {
        throw StateError('Legacy library database could not be migrated');
      }
    }
    return targetPath;
  }

  /// Migrates existing database from previous temporary location to [newPath].
  /// [candidateOldPaths] allows overriding the source paths for testing.
  /// Returns `true` if a migration occurred, `false` otherwise.
  static bool migrateOldDatabaseIfNeeded(
    String newPath, {
    List<String>? candidateOldPaths,
  }) {
    // Migration is a process-wide filesystem operation. Without a lock, two
    // app instances can both copy the legacy file and race while publishing
    // the destination (or delete each other's .migrating files).
    final destination = File(newPath);
    destination.parent.createSync(recursive: true);
    final lock = File('$newPath.migrate.lock').openSync(mode: FileMode.append);
    try {
      lock.lockSync(FileLock.exclusive);
      return _migrateOldDatabaseIfNeededLocked(
        newPath,
        candidateOldPaths: candidateOldPaths,
      );
    } finally {
      lock.closeSync();
    }
  }

  static bool _migrateOldDatabaseIfNeededLocked(
    String newPath, {
    List<String>? candidateOldPaths,
  }) {
    final newFile = File(newPath);
    if (newFile.existsSync()) {
      return false;
    }
    candidateOldPaths ??= _legacyDatabasePaths;

    final migratingMain = File('$newPath.migrating');
    final migratingWal = File('$newPath-wal.migrating');
    final migratingShm = File('$newPath-shm.migrating');

    void cleanupTempFiles() {
      try {
        if (migratingMain.existsSync()) migratingMain.deleteSync();
      } catch (_) {}
      try {
        if (migratingWal.existsSync()) migratingWal.deleteSync();
      } catch (_) {}
      try {
        if (migratingShm.existsSync()) migratingShm.deleteSync();
      } catch (_) {}
    }

    cleanupTempFiles();

    for (final oldPath in candidateOldPaths) {
      final oldFile = File(oldPath);
      if (oldFile.existsSync()) {
        bool renamedWal = false;
        bool renamedShm = false;
        bool renamedMain = false;
        try {
          newFile.parent.createSync(recursive: true);
          oldFile.copySync(migratingMain.path);

          final wal = File('$oldPath-wal');
          if (wal.existsSync()) wal.copySync(migratingWal.path);

          final shm = File('$oldPath-shm');
          if (shm.existsSync()) shm.copySync(migratingShm.path);

          if (migratingWal.existsSync()) {
            migratingWal.renameSync('$newPath-wal');
            renamedWal = true;
          }
          if (migratingShm.existsSync()) {
            migratingShm.renameSync('$newPath-shm');
            renamedShm = true;
          }
          migratingMain.renameSync(newPath);
          renamedMain = true;

          return true;
        } catch (e, st) {
          try {
            if (GetIt.instance.isRegistered<AppLogger>()) {
              GetIt.instance<AppLogger>().error(
                'Database migration failed for $oldPath',
                error: e,
                stackTrace: st,
              );
            } else {
              stderr.writeln(
                'Database migration failed for $oldPath (AppLogger not ready): $e',
              );
            }
          } catch (_) {
            try {
              stderr.writeln('Database migration failed for $oldPath: $e');
            } catch (_) {}
          }
          cleanupTempFiles();
          if (renamedWal) {
            try {
              File('$newPath-wal').deleteSync();
            } catch (_) {}
          }
          if (renamedShm) {
            try {
              File('$newPath-shm').deleteSync();
            } catch (_) {}
          }
          if (renamedMain) {
            try {
              File(newPath).deleteSync();
            } catch (_) {}
          }
        }
      }
    }
    return false;
  }

  @override
  int get schemaVersion => currentSchemaVersion;

  static const currentSchemaVersion = 7;

  static List<String> get _legacyDatabasePaths {
    final temp = Directory.systemTemp.path;
    return [
      p.join(temp, 'Ahangban', 'ahangban_database.sqlite'),
      p.join(temp, 'musesync_phase1.sqlite'),
      p.join(temp, 'musesync.sqlite'),
      p.join(temp, 'ahangban.sqlite'),
    ];
  }

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (Migrator m) async {
      await m.createAll();
    },
    onUpgrade: (Migrator m, int from, int to) async {
      if (from < 2) {
        await m.createTable(jobRecords);
      }
      if (from < 3) {
        await m.createTable(songRecords);
      }
      if (from < 4) {
        await m.createTable(providerResponseCaches);
      }
      if (from < 5) {
        await m.createTable(audioAnalysisRecords);
        await m.createTable(duplicateGroupRecords);
        await m.createTable(duplicateGroupMemberRecords);
        await m.createTable(corruptedFileRecords);
      }
      // Tables created by an earlier branch above use the current table
      // definition, so these columns already exist for from < 3 / from < 5.
      // Only alter tables that actually came from a historical schema.
      if (from >= 5 && from < 6) {
        await m.addColumn(corruptedFileRecords, corruptedFileRecords.ignored);
      }
      if (from >= 3 && from < 7) {
        await m.addColumn(songRecords, songRecords.artistName);
        await m.addColumn(songRecords, songRecords.albumTitle);
      }
    },
  );
}

/// Strict requirement: Drift (SQLite) must run in a Background Isolate.
LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    // Acquire the lease before resolving databaseFilePath: that getter may
    // migrate a legacy file, and startup restore must not race an open app.
    final canonicalPath = p.join(
      AppDatabase.databaseDirectoryPath,
      'ahangban_database.sqlite',
    );
    final lease = _DatabaseLease.acquire('$canonicalPath.instance.lock');
    try {
      final file = File(AppDatabase.databaseFilePath);
      await DatabaseRestore.applyPending(
        file.path,
        AppDatabase.currentSchemaVersion,
      );

      // Hosts SQLite work on a dedicated background isolate.
      return NativeDatabase.createInBackground(file).interceptWith(lease);
    } catch (_) {
      lease.release();
      rethrow;
    }
  });
}

class _DatabaseLease extends QueryInterceptor {
  _DatabaseLease(this._file);

  final RandomAccessFile _file;
  bool _released = false;

  static _DatabaseLease acquire(String path) {
    final file = File(path);
    file.parent.createSync(recursive: true);
    final handle = file.openSync(mode: FileMode.append);
    try {
      handle.lockSync(FileLock.exclusive);
      return _DatabaseLease(handle);
    } catch (_) {
      handle.closeSync();
      rethrow;
    }
  }

  void release() {
    if (_released) return;
    _released = true;
    try {
      _file.unlockSync();
    } finally {
      _file.closeSync();
    }
  }

  @override
  Future<void> close(QueryExecutor inner) async {
    try {
      await inner.close();
    } finally {
      release();
    }
  }
}
