import 'dart:convert';
import 'dart:io';

import 'package:app/db/app_database.dart';
import 'package:drift/drift.dart';
import 'package:crypto/crypto.dart';

enum FileOperationPhase {
  prepared,
  executing,
  fileCommitted,
  databaseCommitted,
  completed,
}

/// A point-in-time observation for recovery review. It grants no permission
/// to delete or overwrite a path, which may change after inspection.
class FileOperationObservation {
  const FileOperationObservation(this.path, this.kind, {this.sha256Hex});

  final String path;
  final FileSystemEntityType kind;
  final String? sha256Hex;
}

class FileOperationInspection {
  const FileOperationInspection(this.id, this.phase, this.details, this.paths);

  final String id;
  final FileOperationPhase phase;
  final Map<String, String> details;
  final List<FileOperationObservation> paths;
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

  /// Finish entries whose database commit was already recorded. This only
  /// updates journal metadata and never accesses media paths. Earlier phases
  /// remain available for manual review.
  Future<int> completeDatabaseCommitted() async {
    return _db.transaction(() async {
      final rows = await (_db.select(
        _db.appMetas,
      )..where((table) => table.key.like('$_keyPrefix%'))).get();
      var completed = 0;
      for (final row in rows) {
        final state = jsonDecode(row.value) as Map<String, dynamic>;
        if (state['phase'] != FileOperationPhase.databaseCommitted.name) {
          continue;
        }
        state['phase'] = FileOperationPhase.completed.name;
        await (_db.update(_db.appMetas)
              ..where((table) => table.id.equals(row.id)))
            .write(AppMetasCompanion(value: Value(jsonEncode(state))));
        completed++;
      }
      return completed;
    });
  }

  /// Collect evidence without changing files or advancing journal phases.
  /// Unreadable files propagate an error so they cannot be mistaken for absent
  /// or verified content. Links are reported without following them.
  Future<FileOperationInspection> inspect(String id) async {
    final row = await (_db.select(
      _db.appMetas,
    )..where((table) => table.key.equals('$_keyPrefix$id'))).getSingle();
    final state = jsonDecode(row.value) as Map<String, dynamic>;
    final details = Map<String, String>.from(state['details'] as Map);
    final paths = <FileOperationObservation>[];
    final uniquePaths = <String>{
      if (details['beforePath'] case final String path when path.isNotEmpty)
        path,
      if (details['afterPath'] case final String path when path.isNotEmpty)
        path,
      if (details['sourcePath'] case final String path when path.isNotEmpty)
        path,
      if (details['destinationPath'] case final String path
          when path.isNotEmpty)
        path,
    };
    for (final path in uniquePaths) {
      final kind = await FileSystemEntity.type(path, followLinks: false);
      String? digest;
      if (kind == FileSystemEntityType.file) {
        digest = (await sha256.bind(File(path).openRead()).first).toString();
      }
      paths.add(FileOperationObservation(path, kind, sha256Hex: digest));
    }
    return FileOperationInspection(
      id,
      FileOperationPhase.values.byName(state['phase'] as String),
      Map.unmodifiable(details),
      List.unmodifiable(paths),
    );
  }
}
