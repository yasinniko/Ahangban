import 'dart:convert';

import 'package:app/db/app_database.dart';
import 'package:drift/drift.dart';

enum FileOperationPhase {
  prepared,
  executing,
  fileCommitted,
  databaseCommitted,
  completed,
}

/// Persists file operation intent separately from the filesystem and index.
class FileOperationJournal {
  const FileOperationJournal(this._db);

  static const _keyPrefix = 'file-operation:';
  final AppDatabase _db;

  Future<void> prepare(String id, Map<String, String> details) async {
    await _db
        .into(_db.appMetas)
        .insert(
          AppMetasCompanion.insert(
            key: '$_keyPrefix$id',
            value: jsonEncode({
              'details': details,
              'phase': FileOperationPhase.prepared.name,
              'startedAt': DateTime.now().toUtc().toIso8601String(),
            }),
          ),
        );
  }

  Future<void> advance(String id, FileOperationPhase phase) async {
    await _db.transaction(() async {
      final row = await (_db.select(
        _db.appMetas,
      )..where((table) => table.key.equals('$_keyPrefix$id'))).getSingle();
      final state = jsonDecode(row.value) as Map<String, dynamic>;
      if (phase.index !=
          FileOperationPhase.values.byName(state['phase'] as String).index +
              1) {
        throw StateError('Unexpected file operation phase for $id');
      }
      state['phase'] = phase.name;
      await (_db.update(_db.appMetas)
            ..where((table) => table.id.equals(row.id)))
          .write(AppMetasCompanion(value: Value(jsonEncode(state))));
    });
  }

  Future<List<String>> interrupted() async {
    final rows = await (_db.select(
      _db.appMetas,
    )..where((table) => table.key.like('$_keyPrefix%'))).get();
    return [
      for (final row in rows)
        if ((jsonDecode(row.value) as Map<String, dynamic>)['phase'] !=
            FileOperationPhase.completed.name)
          row.key.substring(_keyPrefix.length),
    ];
  }
}
