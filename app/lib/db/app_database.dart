import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:injectable/injectable.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'database_location.dart';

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

  // A claim survives restart; paused/resumed work cannot be reclaimed until
  // the previous worker has left its cooperative boundary.
  TextColumn get leaseToken => text().nullable()();
  BoolColumn get recoveryReview =>
      boolean().withDefault(const Constant(false))();
  TextColumn get importSessionId => text().nullable()();
  TextColumn get importPathKey => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// One durable import, including interrupted discovery and terminal counters.
class ImportSessionRecords extends Table {
  TextColumn get id => text()();
  TextColumn get rootPath => text()();
  TextColumn get state => text()();
  BoolColumn get scanComplete => boolean().withDefault(const Constant(false))();
  TextColumn get scanLease => text().nullable()();
  IntColumn get total => integer().withDefault(const Constant(0))();
  IntColumn get discovered => integer().withDefault(const Constant(0))();
  IntColumn get queued => integer().withDefault(const Constant(0))();
  IntColumn get processed => integer().withDefault(const Constant(0))();
  IntColumn get skipped => integer().withDefault(const Constant(0))();
  IntColumn get failed => integer().withDefault(const Constant(0))();
  IntColumn get cancelled => integer().withDefault(const Constant(0))();
  IntColumn get scanErrors => integer().withDefault(const Constant(0))();
  TextColumn get errorMessage => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Idempotent discovery journal, read one path at a time during streaming.
class ImportEntryRecords extends Table {
  TextColumn get sessionId => text().references(ImportSessionRecords, #id)();
  TextColumn get pathKey => text()();
  TextColumn get filePath => text()();
  TextColumn get disposition => text()();
  TextColumn get errorMessage => text().nullable()();

  @override
  Set<Column> get primaryKey => {sessionId, pathKey};
}

/// Local library songs (foundation for Phase 4 virtualized UI).
class SongRecords extends Table {
  TextColumn get id => text()();
  TextColumn get filePath => text().unique()();
  TextColumn get title => text()();
  TextColumn get albumId => text().nullable()();
  TextColumn get artistId => text().nullable()();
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
    ImportSessionRecords,
    ImportEntryRecords,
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

  /// Absolute path of the live SQLite file (backup / restore).
  static String get databaseFilePath {
    final location = _location;
    if (location == null || !location.activated) {
      throw StateError('Database location has not been activated');
    }
    return location.path;
  }

  static bool reservesDatabasePath(String destination) =>
      _location?.reservesPath(destination) ?? false;

  @override
  int get schemaVersion => 7;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (Migrator m) async {
      await m.createAll();
      await _createImportIndexes();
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
      if (from < 6 && from >= 5) {
        await m.addColumn(corruptedFileRecords, corruptedFileRecords.ignored);
      }
      // from < 2 creates the current JobRecords table above.
      if (from < 7) {
        if (from >= 2) {
          await m.addColumn(jobRecords, jobRecords.leaseToken);
          await m.addColumn(jobRecords, jobRecords.recoveryReview);
          await m.addColumn(jobRecords, jobRecords.importSessionId);
          await m.addColumn(jobRecords, jobRecords.importPathKey);
        }
        await m.createTable(importSessionRecords);
        await m.createTable(importEntryRecords);
        await _createImportIndexes();
      }
    },
  );

  Future<void> _createImportIndexes() async {
    await customStatement(
      'CREATE UNIQUE INDEX IF NOT EXISTS job_import_path_unique '
      "ON job_records(import_path_key) WHERE status IN ('pending','running','paused','completed') OR lease_token IS NOT NULL",
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS job_import_session_status '
      'ON job_records(import_session_id, status, created_at)',
    );
  }

  // Held until process exit. Startup recovery must not revoke a live worker
  // in another application process using the same SQLite file.
  static DatabaseLocation? _location;
  static Future<DatabaseLocation> acquireProcessLock() async {
    if (_location != null) {
      throw StateError('Database location already prepared');
    }
    final support = await getApplicationSupportDirectory();
    final directory = Directory(p.join(support.path, 'database'));
    await directory.create(recursive: true);
    return _location = await DatabaseLocation.prepare(
      legacyPath: p.join(Directory.systemTemp.path, 'musesync_phase1.sqlite'),
      durablePath: p.join(directory.path, 'musesync_phase1.sqlite'),
    );
  }

  static bool get holdsProcessLock => _location?.activated ?? false;

  static Future<void> completeInitialization() async {
    final location = _location;
    if (location == null) throw StateError('Database not prepared');
    await location.completeInitialization();
  }
}

/// Strict requirement: Drift (SQLite) must run in a Background Isolate.
LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final file = File(AppDatabase.databaseFilePath);

    // Hosts SQLite work on a dedicated background isolate.
    return NativeDatabase.createInBackground(file);
  });
}
