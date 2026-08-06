import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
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

@DriftDatabase(tables: [AppMetas, JobRecords, SongRecords, ProviderResponseCaches])
@lazySingleton
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  /// Test/override constructor.
  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 4;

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
        },
      );
}

/// Strict requirement: Drift (SQLite) must run in a Background Isolate.
LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final file = File(
      p.join(Directory.systemTemp.path, 'musesync_phase1.sqlite'),
    );

    // Hosts SQLite work on a dedicated background isolate.
    return NativeDatabase.createInBackground(file);
  });
}
