import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:crypto/crypto.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart';

part 'offline_restore_review.dart';

enum DatabaseStartupMode { ready, confirmMigration, confirmFresh }

/// The only startup handoff to the live Drift connection. Explicit paths are
/// injectable for isolated native tests; production resolves them via the
/// platform support-directory plugin.
class DatabaseLocation {
  DatabaseLocation._(this.legacyPath, this.path, this._locks, this.mode);

  final String legacyPath;
  final String path;
  final List<RandomAccessFile> _locks;
  final DatabaseStartupMode mode;
  bool _closed = false;
  bool _activated = false;
  bool _transitioning = false;

  bool get activated => !_closed && _activated;
  File get _intent => File('$path.location-intent');
  File get _verified => File('$path.location-verified');
  File get _activation => File('$path.location-activated');
  File get _complete => File('$path.location-complete');

  // POSIX advisory file locks are process-scoped; reject duplicate prepares
  // within this isolate as well as competing application processes.
  static final Set<String> _heldPaths = {};
  static String _pathKey(String path) =>
      Platform.isWindows ? path.toLowerCase() : path;

  static const _verifiedValue = 'verified-v1\n';
  static const _activatedValue = 'activated-v1\n';
  static const _completeValue = 'complete-v1\n';

  static String _canonical(String file) {
    final abs = p.absolute(file);
    final parent = Directory(p.dirname(abs));
    // Enumerating the parent distinguishes a genuinely absent file from an
    // inaccessible directory. Never treat a permission failure as absence.
    parent.listSync(followLinks: false);
    return p.join(parent.resolveSymbolicLinksSync(), p.basename(abs));
  }

  static bool _regular(String file) {
    final type = FileSystemEntity.typeSync(file, followLinks: false);
    if (type == FileSystemEntityType.notFound) {
      // Re-enumerate the already-resolved parent, to fail on access errors.
      final entries = Directory(p.dirname(file)).listSync(followLinks: false);
      if (entries.any((entry) => p.equals(entry.path, file))) {
        throw StateError('Database path cannot be inspected');
      }
      return false;
    }
    if (type != FileSystemEntityType.file) {
      throw StateError('Database path is not an ordinary file');
    }
    return true;
  }

  static bool _sidecars(String file) {
    var found = false;
    for (final suffix in ['-wal', '-shm', '-journal']) {
      found = _regular('$file$suffix') || found;
    }
    return found;
  }

  static Future<RandomAccessFile> _lock(String file) async {
    _regular(file);
    final handle = await File(file).open(mode: FileMode.append);
    try {
      await handle.lock(FileLock.exclusive);
      return handle;
    } catch (_) {
      await handle.close();
      rethrow;
    }
  }

  static Future<void> _writeNew(File file, String text) async {
    await file.create(exclusive: true);
    await file.writeAsString(text, flush: true);
  }

  static void _checkMarker(File marker, String value) {
    if (!_regular(marker.path) ||
        marker.lengthSync() != value.length ||
        marker.readAsStringSync() != value) {
      throw StateError('Database initialization marker is invalid');
    }
  }

  String _intentData(String kind) =>
      jsonEncode({'version': 1, 'kind': kind, 'legacyPath': legacyPath});

  static const _legacyTables = <String>[
    'app_metas',
    'job_records',
    'song_records',
    'provider_response_caches',
    'audio_analysis_records',
    'duplicate_group_records',
    'duplicate_group_member_records',
    'corrupted_file_records',
    'import_session_records',
    'import_entry_records',
  ];

  static int _checkDb(Database db, {bool finalSchema = false}) {
    final version = db.select('PRAGMA user_version').single.columnAt(0) as int;
    if (version < 1 || version > 7 || (finalSchema && version != 7)) {
      throw StateError('Unexpected database schema version');
    }
    final count = switch (version) {
      1 => 1,
      2 => 2,
      3 => 3,
      4 => 4,
      5 || 6 => 8,
      7 => 10,
      _ => throw StateError('Unexpected database schema'),
    };
    final names = db
        .select(
          "SELECT name FROM sqlite_schema WHERE type='table' AND name NOT LIKE 'sqlite_%'",
        )
        .map((row) => row['name'] as String)
        .toSet();
    if (names.length != count ||
        !names.containsAll(_legacyTables.take(count))) {
      throw StateError('Database does not have the expected Ahangban tables');
    }
    final integrity = db.select('PRAGMA integrity_check');
    if (integrity.length != 1 || integrity.single.columnAt(0) != 'ok') {
      throw StateError('Database integrity check failed');
    }
    if (db.select('PRAGMA foreign_key_check').isNotEmpty) {
      throw StateError('Database foreign key validation failed');
    }
    return version;
  }

  static void _checkIdle(Database db) {
    if (db
            .select(
              "SELECT 1 FROM job_records WHERE status NOT IN ('completed','failed','cancelled') OR lease_token IS NOT NULL OR recovery_review <> 0 LIMIT 1",
            )
            .isNotEmpty ||
        db
            .select(
              "SELECT 1 FROM import_session_records WHERE state NOT IN ('completed','failed','cancelled') OR scan_lease IS NOT NULL LIMIT 1",
            )
            .isNotEmpty) {
      throw StateError(
        'Active or uncertain library work requires review before offline restore',
      );
    }
  }

  static bool _valueEqual(Object? a, Object? b) {
    if (a is List<int> && b is List<int>) {
      if (a.length != b.length) return false;
      for (var i = 0; i < a.length; i++) {
        if (a[i] != b[i]) return false;
      }
      return true;
    }
    return a.runtimeType == b.runtimeType && a == b;
  }

  /// Compare ordered row cursors without materializing the library. The
  /// online SQLite backup preserves rowids and sqlite_sequence as well.
  static void _compareQuery(Database source, Database copy, String sql) {
    final a = source.prepare(sql);
    try {
      final b = copy.prepare(sql);
      try {
        final ca = a.selectCursor(), cb = b.selectCursor();
        while (true) {
          final hasA = ca.moveNext(), hasB = cb.moveNext();
          if (hasA != hasB) throw StateError('Snapshot row count mismatch');
          if (!hasA) break;
          if (ca.columnNames.length != cb.columnNames.length) {
            throw StateError('Snapshot column count mismatch');
          }
          for (var i = 0; i < ca.columnNames.length; i++) {
            if (ca.columnNames[i] != cb.columnNames[i] ||
                !_valueEqual(ca.current.columnAt(i), cb.current.columnAt(i))) {
              throw StateError('Snapshot row differs from source');
            }
          }
        }
      } finally {
        b.close();
      }
    } finally {
      a.close();
    }
  }

  static void _verifySnapshot(Database source, Database copy) {
    if (_checkDb(source) != _checkDb(copy)) {
      throw StateError('Snapshot schema version differs');
    }
    _compareQuery(
      source,
      copy,
      'SELECT type,name,tbl_name,sql FROM sqlite_schema ORDER BY type,name',
    );
    for (final row in source.select(
      "SELECT name FROM sqlite_schema WHERE type='table' ORDER BY name",
    )) {
      final table = (row['name'] as String).replaceAll('"', '""');
      _compareQuery(
        source,
        copy,
        'SELECT rowid,* FROM "$table" ORDER BY rowid',
      );
    }
  }

  Future<void> _snapshot({required bool create}) {
    final from = legacyPath;
    final to = path;
    return Isolate.run(
      () => DatabaseLocation._snapshotFiles(from, to, create: create),
    );
  }

  static Database _openSnapshotSource(String sourcePath, bool hasSidecars) {
    return hasSidecars
        ? sqlite3.open(sourcePath, mode: OpenMode.readOnly)
        : sqlite3.open(
            Uri.file(sourcePath, windows: Platform.isWindows)
                .replace(queryParameters: {'mode': 'ro', 'immutable': '1'})
                .toString(),
            mode: OpenMode.readOnly,
            uri: true,
          );
  }

  static Future<void> _snapshotFiles(
    String legacyPath,
    String path, {
    required bool create,
    bool requireIdle = false,
  }) async {
    if (!_regular(legacyPath) || File(legacyPath).lengthSync() == 0) {
      throw StateError('Legacy database unavailable or empty');
    }
    if (_regular(path) && FileSystemEntity.identicalSync(legacyPath, path)) {
      throw StateError('Legacy and durable database are the same file');
    }
    final hasSidecars = _sidecars(legacyPath);
    final beforeMain = File(legacyPath).statSync();
    final beforeWal = File('$legacyPath-wal').statSync();
    // A clean database with no journal sidecars can be read as immutable
    // while we hold the old app lock. This avoids SQLite creating empty
    // WAL/SHM files when WAL mode persisted across a clean shutdown.
    // Never use immutable when a WAL or journal exists: committed WAL pages
    // must participate in the logical copy. The stat checks below detect
    // ordinary external changes in either case.
    final source = _openSnapshotSource(legacyPath, hasSidecars);
    try {
      source.execute('PRAGMA query_only=ON');
      final dataVersion = source
          .select('PRAGMA data_version')
          .single
          .columnAt(0);
      source.execute('BEGIN');
      try {
        _checkDb(source, finalSchema: requireIdle);
        if (requireIdle) _checkIdle(source);
        if (create) {
          await File(path).create(exclusive: true);
        }
        final copy = sqlite3.open(
          path,
          mode: create ? OpenMode.readWrite : OpenMode.readOnly,
        );
        try {
          if (create) {
            // SQLite online backup captures committed WAL pages logically;
            // never copy or checkpoint the live legacy DB or its sidecars.
            await source.backup(copy, nPage: -1).drain<void>();
            copy.execute('PRAGMA journal_mode=DELETE');
          }
          _verifySnapshot(source, copy);
          if (requireIdle) _checkIdle(copy);
        } finally {
          copy.close();
        }
      } finally {
        source.execute('ROLLBACK');
      }
      if (source.select('PRAGMA data_version').single.columnAt(0) !=
          dataVersion) {
        throw StateError('Legacy database changed during verification');
      }
    } finally {
      source.close();
    }
    // Advisory locks exclude other app instances. Detect ordinary external
    // file changes too; this is not a defense against a malicious same-user
    // process changing paths or spoofing timestamps.
    bool sameStat(FileStat a, FileStat b) =>
        a.type == b.type &&
        a.size == b.size &&
        a.modified == b.modified &&
        a.changed == b.changed;
    if (!sameStat(beforeMain, File(legacyPath).statSync()) ||
        !sameStat(beforeWal, File('$legacyPath-wal').statSync())) {
      throw StateError('Legacy database or WAL changed during verification');
    }
  }

  static Future<void> _verifyFinal(String path) => Isolate.run(() {
    final db = sqlite3.open(path, mode: OpenMode.readOnly);
    try {
      _checkDb(db, finalSchema: true);
    } finally {
      db.close();
    }
  });

  /// Own both old and new lock files for the entire app lifetime. Never remove
  /// either lock file, legacy database, or its journal/WAL/SHM.
  static Future<DatabaseLocation> prepare({
    required String legacyPath,
    required String durablePath,
  }) => _prepare(legacyPath: legacyPath, durablePath: durablePath);

  static Future<DatabaseLocation> _prepare({
    required String legacyPath,
    required String durablePath,
    bool requireInitialized = false,
    bool allowRestoreReview = false,
  }) async {
    final legacy = _canonical(legacyPath);
    final durable = _canonical(durablePath);
    if (p.equals(legacy, durable)) throw StateError('Database paths alias');
    final keys = [_pathKey(legacy), _pathKey(durable)];
    if (keys.any(_heldPaths.contains)) {
      throw StateError('Database location is already held in this process');
    }
    _heldPaths.addAll(keys);
    final locks = <RandomAccessFile>[];
    try {
      locks.add(await _lock('$legacy.lock'));
      locks.add(await _lock('$durable.lock'));
      final location = DatabaseLocation._(
        legacy,
        durable,
        locks,
        DatabaseStartupMode.ready,
      );
      if (!allowRestoreReview && _RestoreFiles(durable).anyArtifact()) {
        throw StateError('Offline restore review exists; startup is held');
      }
      if (requireInitialized &&
          (!_regular(location._intent.path) ||
              !_regular(location._complete.path))) {
        throw StateError(
          'Offline restore requires an initialized durable library',
        );
      }
      final legacyExists = _regular(legacy);
      final legacySidecars = _sidecars(legacy);
      final durableExists = _regular(durable);
      final durableSidecars = _sidecars(durable);
      if (!legacyExists && legacySidecars ||
          !durableExists && durableSidecars) {
        throw StateError('Database sidecars exist without the main database');
      }
      if (legacyExists &&
          durableExists &&
          FileSystemEntity.identicalSync(legacy, durable)) {
        throw StateError('Database files alias');
      }

      if (_regular(location._intent.path)) {
        final marker = location._intent;
        if (marker.lengthSync() > 65536) {
          throw StateError('Database initialization marker is too large');
        }
        final raw = marker.readAsStringSync();
        final migration = raw == location._intentData('migration');
        if (!migration && raw != location._intentData('fresh')) {
          throw StateError('Database initialization identity changed');
        }
        if (_regular(location._complete.path)) {
          _checkMarker(location._complete, _completeValue);
          _checkMarker(location._activation, _activatedValue);
          if (migration) {
            _checkMarker(location._verified, _verifiedValue);
          } else if (_regular(location._verified.path)) {
            throw StateError('Unexpected migration marker');
          }
          if (!durableExists || File(durable).lengthSync() == 0) {
            throw StateError('Previously initialized database is missing');
          }
          await _verifyFinal(durable);
          location._activated = true;
          return location;
        }
        // A previously verified snapshot that was not activated may be
        // rechecked and presented again. Never replay an activated migration.
        if (migration &&
            !_regular(location._activation.path) &&
            durableExists &&
            legacyExists) {
          _checkMarker(location._verified, _verifiedValue);
          final pending = DatabaseLocation._(
            legacy,
            durable,
            locks,
            DatabaseStartupMode.confirmMigration,
          );
          await pending._snapshot(create: false);
          return pending;
        }
        throw StateError('Interrupted database initialization requires review');
      }

      if (durableExists ||
          durableSidecars ||
          _regular(location._verified.path) ||
          _regular(location._activation.path) ||
          _regular(location._complete.path)) {
        throw StateError(
          'Unrecognized durable database or marker; no overwrite',
        );
      }
      if (!legacyExists) {
        return DatabaseLocation._(
          legacy,
          durable,
          locks,
          DatabaseStartupMode.confirmFresh,
        );
      }
      final pending = DatabaseLocation._(
        legacy,
        durable,
        locks,
        DatabaseStartupMode.confirmMigration,
      );
      await _writeNew(pending._intent, pending._intentData('migration'));
      await pending._snapshot(create: true);
      await _writeNew(pending._verified, _verifiedValue);
      return pending;
    } catch (_) {
      try {
        for (final lock in locks.reversed) {
          await lock.close();
        }
      } finally {
        _heldPaths.removeAll(keys);
      }
      rethrow;
    }
  }

  /// Explicitly approved by the first-run UI, after verified migration
  /// snapshot. Fresh creation is also always explicit, never a silent fallback.
  Future<void> activate() async {
    if (_closed || _activated || _transitioning) {
      throw StateError('Database activation is unavailable');
    }
    _transitioning = true;
    try {
      if (mode == DatabaseStartupMode.confirmFresh) {
        if (_regular(legacyPath) ||
            _sidecars(legacyPath) ||
            _regular(path) ||
            _sidecars(path)) {
          throw StateError('Database appeared; review instead of creating');
        }
        await _writeNew(_intent, _intentData('fresh'));
        await File(path).create(exclusive: true);
      } else if (mode == DatabaseStartupMode.confirmMigration) {
        await _snapshot(create: false);
      } else {
        throw StateError('Unexpected database initialization mode');
      }
      await _writeNew(_activation, _activatedValue);
      _activated = true;
    } finally {
      _transitioning = false;
    }
  }

  /// Called only after Drift initialization, migration and bootstrap succeed.
  /// A failure/crash before this marker is never silently retried.
  Future<void> completeInitialization() async {
    if (!activated) throw StateError('Database is not activated');
    if (mode == DatabaseStartupMode.ready) return;
    await _verifyFinal(path);
    await _writeNew(_complete, _completeValue);
  }

  /// Reject backup destinations overlapping either database, its sidecars,
  /// locks or markers (even if a particular reserved file is absent).
  bool reservesPath(String destination) {
    final target = _canonical(destination);
    for (final base in [legacyPath, path]) {
      for (final suffix in [
        '',
        '-wal',
        '-shm',
        '-journal',
        '.lock',
        '.location-intent',
        '.location-verified',
        '.location-activated',
        '.location-complete',
        ..._RestoreFiles.suffixes,
      ]) {
        if (p.equals(target, '$base$suffix')) return true;
      }
    }
    return false;
  }

  /// Used by isolated tests and a declined pre-activation confirmation only.
  Future<void> close() async {
    if (_closed) return;
    if (_transitioning) throw StateError('Database activation in progress');
    _closed = true;
    try {
      for (final lock in _locks.reversed) {
        await lock.close();
      }
    } finally {
      _heldPaths.removeAll([_pathKey(legacyPath), _pathKey(path)]);
    }
  }
}
