import 'dart:io';

import 'package:app/core/errors/app_failure.dart';
import 'package:app/data/job_queue/job_mapper.dart';
import 'package:app/data/scanner/local_directory_scanner.dart';
import 'package:app/db/app_database.dart';
import 'package:app/domain/entities/import_session.dart';
import 'package:app/domain/entities/job.dart';
import 'package:drift/drift.dart';
import 'package:injectable/injectable.dart';
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';

/// All journal writes, per-path deduplication, and session counters are atomic.
@lazySingleton
class DriftImportRepository {
  DriftImportRepository(this._db);
  final AppDatabase _db;
  static const _uuid = Uuid();
  static const _mapper = JobMapper();

  static String pathKey(String path) {
    final absolute = p.normalize(p.absolute(path));
    // Windows desktop normally has case-insensitive file names. Do not fold
    // case on Linux/macOS (case-sensitive volumes are valid).
    return Platform.isWindows ? absolute.toLowerCase() : absolute;
  }

  ImportSession _domain(ImportSessionRecord row) => ImportSession(
    id: row.id,
    rootPath: row.rootPath,
    state: ImportState.values.byName(row.state),
    scanComplete: row.scanComplete,
    total: row.total,
    discovered: row.discovered,
    queued: row.queued,
    processed: row.processed,
    skipped: row.skipped,
    failed: row.failed,
    cancelled: row.cancelled,
    scanErrors: row.scanErrors,
    errorMessage: row.errorMessage,
  );

  Future<ImportSessionRecord> _row(String id) => (_db.select(
    _db.importSessionRecords,
  )..where((t) => t.id.equals(id))).getSingle();

  Future<ImportSession> get(String id) async => _domain(await _row(id));

  Future<ImportSession> create(String root) async {
    if (root.trim().isEmpty) {
      throw const ValidationFailure('Choose a directory first');
    }
    var normalized = p.normalize(p.absolute(root));
    // A chosen symlink/junction root should identify the same canonical tree.
    // Unreadable or removed roots still create a durable failed session.
    try {
      normalized = p.normalize(
        await Directory(normalized).resolveSymbolicLinks(),
      );
    } on FileSystemException {
      // The scanner reports the actual root failure.
    }
    final id = _uuid.v4();
    final now = DateTime.now().toUtc();
    await _db
        .into(_db.importSessionRecords)
        .insert(
          ImportSessionRecordsCompanion.insert(
            id: id,
            rootPath: normalized,
            state: 'scanning',
            createdAt: now,
            updatedAt: now,
          ),
        );
    return get(id);
  }

  Stream<List<ImportSession>> watchSessions() =>
      (_db.select(_db.importSessionRecords)
            ..orderBy([
              (t) => OrderingTerm.desc(
                t.state.isIn(['scanning', 'processing', 'paused']),
              ),
              (t) => OrderingTerm.desc(t.createdAt),
            ])
            ..limit(30))
          .watch()
          .map((rows) => rows.map(_domain).toList(growable: false));

  Future<List<ImportSession>> activeSessions() async =>
      (await (_db.select(_db.importSessionRecords)
                ..where((t) => t.state.isIn(['scanning', 'processing']))
                ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
              .get())
          .map(_domain)
          .toList(growable: false);

  Stream<List<Job>> watchActiveJobs(String id) =>
      (_db.select(_db.jobRecords)
            ..where(
              (t) =>
                  t.importSessionId.equals(id) &
                  t.status.isIn(['pending', 'running', 'paused']),
            )
            ..orderBy([
              (t) => OrderingTerm.desc(t.status),
              (t) => OrderingTerm.asc(t.createdAt),
            ])
            ..limit(20))
          .watch()
          .map((rows) => rows.map(_mapper.toDomain).toList(growable: false));

  Stream<List<Job>> watchFailedJobs(String id) =>
      (_db.select(_db.jobRecords)
            ..where(
              (t) => t.importSessionId.equals(id) & t.status.equals('failed'),
            )
            ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)])
            ..limit(20))
          .watch()
          .map((rows) => rows.map(_mapper.toDomain).toList(growable: false));

  Stream<List<String>> watchScanIssues(String id) =>
      (_db.select(_db.importEntryRecords)
            ..where(
              (t) => t.sessionId.equals(id) & t.disposition.equals('error'),
            )
            ..limit(20))
          .watch()
          .map(
            (rows) => rows
                .map((e) => '${e.filePath}: ${e.errorMessage}')
                .toList(growable: false),
          );

  Future<void> _write(String id, ImportSessionRecordsCompanion data) =>
      (_db.update(
        _db.importSessionRecords,
      )..where((t) => t.id.equals(id))).write(data);

  Future<String?> claimScan(String id) => _db.transaction(() async {
    final row = await _row(id);
    if (row.state != 'scanning' || row.scanComplete || row.scanLease != null) {
      return null;
    }
    final token = _uuid.v4();
    await _write(id, ImportSessionRecordsCompanion(scanLease: Value(token)));
    return token;
  });

  Future<bool> record(
    String id,
    String token,
    Discovery entry,
  ) => _db.transaction(() async {
    final row = await _row(id);
    if (row.state != 'scanning' || row.scanLease != token) return false;
    final normalized = p.normalize(p.absolute(entry.path));
    final key = pathKey(normalized);
    // A path can be discovered again after resume/restart, without recounting.
    final previous =
        await (_db.select(_db.importEntryRecords)
              ..where((t) => t.sessionId.equals(id) & t.pathKey.equals(key)))
            .getSingleOrNull();
    if (previous != null) return true;

    var disposition = entry.error != null ? 'error' : 'unsupported';
    var created = 0;
    if (entry.supported) {
      // Existing rows from earlier scans (before schema 7) lack importPathKey.
      // Check canonical paths plus exact legacy payload; never re-enqueue a
      // completed song or a path already owned by another import.
      final exactSong =
          await (_db.select(_db.songRecords)
                ..where(
                  (t) => Platform.isWindows
                      ? t.filePath.lower().equals(key)
                      : t.filePath.equals(normalized),
                )
                ..limit(1))
              .getSingleOrNull();
      final pathJob =
          await (_db.select(_db.jobRecords)
                ..where(
                  (t) =>
                      t.importPathKey.equals(key) &
                      (t.status.isIn([
                            'pending',
                            'running',
                            'paused',
                            'completed',
                          ]) |
                          t.leaseToken.isNotNull()),
                )
                ..limit(1))
              .getSingleOrNull();
      final legacy = await _db
          .customSelect(
            "SELECT id FROM job_records WHERE import_path_key IS NULL AND type = ? AND (status IN ('pending','running','paused','completed') OR lease_token IS NOT NULL) "
            'AND CASE WHEN json_valid(payload_json) THEN '
            '${Platform.isWindows ? "lower(json_extract(payload_json, '\$.filePath'))" : "json_extract(payload_json, '\$.filePath')"} '
            '= ? ELSE 0 END LIMIT 1',
            variables: [Variable('audioParse'), Variable(key)],
            readsFrom: {_db.jobRecords},
          )
          .getSingleOrNull();
      disposition = 'duplicate';
      if (exactSong == null && pathJob == null && legacy == null) {
        final job = Job(
          id: _uuid.v4(),
          type: JobType.audioParse,
          status: JobStatus.pending,
          createdAt: DateTime.now().toUtc(),
          payload: {'filePath': normalized, 'importSessionId': id},
        );
        await _db
            .into(_db.jobRecords)
            .insert(
              _mapper
                  .toInsertCompanion(job)
                  .copyWith(
                    importSessionId: Value(id),
                    importPathKey: Value(key),
                  ),
            );
        created = 1;
        disposition = 'queued';
      }
    }
    await _db
        .into(_db.importEntryRecords)
        .insert(
          ImportEntryRecordsCompanion.insert(
            sessionId: id,
            pathKey: key,
            filePath: normalized,
            disposition: disposition,
            errorMessage: Value(entry.error),
          ),
        );
    await _write(
      id,
      ImportSessionRecordsCompanion(
        total: Value(row.total + (entry.error == null ? 1 : 0)),
        discovered: Value(row.discovered + (entry.supported ? 1 : 0)),
        queued: Value(row.queued + created),
        skipped: Value(
          row.skipped + (entry.error == null && created == 0 ? 1 : 0),
        ),
        scanErrors: Value(row.scanErrors + (entry.error == null ? 0 : 1)),
        updatedAt: Value(DateTime.now().toUtc()),
      ),
    );
    return true;
  });

  Future<void> finishScan(String id, String token) => _db.transaction(() async {
    final row = await _row(id);
    if (row.state != 'scanning' || row.scanLease != token) return;
    await _write(
      id,
      ImportSessionRecordsCompanion(
        scanComplete: const Value(true),
        state: Value(
          row.queued == row.processed + row.failed + row.cancelled
              ? 'completed'
              : 'processing',
        ),
        updatedAt: Value(DateTime.now().toUtc()),
      ),
    );
  });

  Future<void> releaseScan(String id, String token) =>
      _db.transaction(() async {
        final row = await _row(id);
        if (row.scanLease == token) {
          await _write(
            id,
            const ImportSessionRecordsCompanion(scanLease: Value(null)),
          );
        }
      });

  Future<void> pause(String id) => _db.transaction(() async {
    final row = await _row(id);
    if (!const {'scanning', 'processing'}.contains(row.state)) return;
    await _write(
      id,
      ImportSessionRecordsCompanion(
        state: const Value('paused'),
        updatedAt: Value(DateTime.now().toUtc()),
      ),
    );
    // Keep tokens for in-flight work. Resume cannot claim until release.
    await (_db.update(_db.jobRecords)..where(
          (t) =>
              t.importSessionId.equals(id) &
              t.status.isIn(['running', 'pending']),
        ))
        .write(const JobRecordsCompanion(status: Value('paused')));
  });

  Future<void> resume(String id) => _db.transaction(() async {
    final row = await _row(id);
    if (row.state != 'paused') return;
    final completed =
        row.scanComplete &&
        row.queued == row.processed + row.failed + row.cancelled;
    await _write(
      id,
      ImportSessionRecordsCompanion(
        state: Value(
          completed
              ? 'completed'
              : row.scanComplete
              ? 'processing'
              : 'scanning',
        ),
        updatedAt: Value(DateTime.now().toUtc()),
      ),
    );
    await (_db.update(_db.jobRecords)..where(
          (t) => t.importSessionId.equals(id) & t.status.equals('paused'),
        ))
        .write(const JobRecordsCompanion(status: Value('pending')));
  });

  Future<void> cancel(String id) => _stop(id, 'cancelled');
  Future<void> failScan(String id, String token) =>
      _stop(id, 'failed', token: token);
  Future<void> _stop(
    String id,
    String state, {
    String? token,
  }) => _db.transaction(() async {
    final row = await _row(id);
    if (!const {'scanning', 'processing', 'paused'}.contains(row.state)) return;
    if (token != null && (row.scanLease != token || row.state != 'scanning')) {
      return;
    }
    final now = DateTime.now().toUtc();
    final count =
        await (_db.update(_db.jobRecords)..where(
              (t) =>
                  t.importSessionId.equals(id) &
                  t.status.isIn(['running', 'pending', 'paused']),
            ))
            .write(
              JobRecordsCompanion(
                status: const Value('cancelled'),
                completedAt: Value(now),
                updatedAt: Value(now),
              ),
            );
    await _write(
      id,
      ImportSessionRecordsCompanion(
        state: Value(state),
        cancelled: Value(row.cancelled + count),
        updatedAt: Value(now),
        errorMessage: state == 'failed'
            ? const Value('Root scan failed or became inaccessible')
            : const Value.absent(),
      ),
    );
  });
}
