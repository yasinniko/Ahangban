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

/// Phase 1 foundation schema.
///
/// Domain tables will be introduced in later phases.
@DriftDatabase(tables: [AppMetas])
@lazySingleton
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  /// Test/override constructor.
  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 1;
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
