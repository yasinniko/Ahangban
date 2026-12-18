import 'dart:convert';

import 'package:app/core/errors/app_failure.dart';
import 'package:app/db/app_database.dart';
import 'package:app/domain/repositories/scan_evidence_repository.dart';
import 'package:drift/drift.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

/// Uses the existing application metadata table so old databases need no
/// migration. Evidence is valid only while the matching song still exists.
@LazySingleton(as: ScanEvidenceRepository)
class DriftScanEvidenceRepository implements ScanEvidenceRepository {
  DriftScanEvidenceRepository(this._db);
  final AppDatabase _db;

  String _key(String path) => 'scan-stat-v1:$path';

  AppFailure _failure(Object error, StackTrace stack) =>
      InfrastructureFailure('Scan evidence persistence failed', cause: error);

  @override
  AppTask<ScanFileStamp?> readScanEvidence(String path) =>
      TaskEither.tryCatch(() async {
        final row = await (_db.select(
          _db.appMetas,
        )..where((t) => t.key.equals(_key(path)))).getSingleOrNull();
        if (row == null) return null;
        Object? value;
        try {
          value = jsonDecode(row.value);
        } on FormatException {
          return null;
        }
        if (value is! Map<String, dynamic> ||
            value['size'] is! int ||
            value['modifiedMicros'] is! int ||
            value['changedMicros'] is! int ||
            value['songId'] is! String) {
          return null;
        }
        final songId = value['songId'] as String;
        final song =
            await (_db.select(_db.songRecords)
                  ..where((t) => t.filePath.equals(path) & t.id.equals(songId)))
                .getSingleOrNull();
        if (song == null) return null;
        return ScanFileStamp(
          value['size'] as int,
          value['modifiedMicros'] as int,
          value['changedMicros'] as int,
        );
      }, _failure);

  @override
  AppTask<void> clearScanEvidence(String path) => TaskEither.tryCatch(() async {
    await (_db.delete(
      _db.appMetas,
    )..where((t) => t.key.equals(_key(path)))).go();
  }, _failure);

  @override
  AppTask<void> writeScanEvidence(
    String path,
    String songId,
    ScanFileStamp stamp,
  ) => TaskEither.tryCatch(() async {
    await _db
        .into(_db.appMetas)
        .insert(
          AppMetasCompanion.insert(
            key: _key(path),
            value: jsonEncode({
              'songId': songId,
              'size': stamp.size,
              'modifiedMicros': stamp.modifiedMicros,
              'changedMicros': stamp.changedMicros,
            }),
          ),
          mode: InsertMode.insertOrReplace,
        );
  }, _failure);
}
