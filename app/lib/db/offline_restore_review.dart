part of 'database_location.dart';

/// Fixed *review-only* namespace. Existing files are never removed or reused.
/// A real active-generation handoff is intentionally out of scope until the
/// platform-specific startup and recovery protocol has been qualified.
class _RestoreFiles {
  const _RestoreFiles(this.base);
  final String base;
  static const suffixes = [
    '.restore-intent',
    '.restore-current.sqlite',
    '.restore-current.sqlite-wal',
    '.restore-current.sqlite-shm',
    '.restore-current.sqlite-journal',
    '.restore-candidate.sqlite',
    '.restore-candidate.sqlite-wal',
    '.restore-candidate.sqlite-shm',
    '.restore-candidate.sqlite-journal',
    '.restore-verified',
    '.restore-committed',
  ];
  File get intent => File('$base.restore-intent');
  File get previous => File('$base.restore-current.sqlite');
  File get candidate => File('$base.restore-candidate.sqlite');
  File get verified => File('$base.restore-verified');
  File get committed => File('$base.restore-committed');

  bool anyArtifact() {
    final entries = Directory(p.dirname(base)).listSync(followLinks: false);
    return entries.any(
      (entry) => suffixes.any((suffix) => p.equals(entry.path, '$base$suffix')),
    );
  }

  void checkNoStagedSidecars() {
    if (DatabaseLocation._sidecars(previous.path) ||
        DatabaseLocation._sidecars(candidate.path)) {
      throw StateError('Staged restore snapshot has unexpected sidecars');
    }
  }
}

/// Offline restore review receipt; the candidate is not the live database.
/// No method in this type changes the active database path or app state.
class OfflineRestoreReceipt {
  const OfflineRestoreReceipt._({
    required this.previousSha256,
    required this.candidateSha256,
    required this.confirmationText,
  });
  final String previousSha256;
  final String candidateSha256;
  final String confirmationText;
}

/// Unexposed offline review core. The app's existing Restore action remains
/// disabled: it must not use this API while Drift or an app process is running.
/// Acquires the existing application locks itself and refuses an uninitialized
/// destination. Tests provide explicit disposable paths only.
class OfflineRestoreReview {
  OfflineRestoreReview._(
    this._location,
    this._files,
    this._backupPath,
    this.receipt,
    this._verified,
  );
  final DatabaseLocation _location;
  final _RestoreFiles _files;
  final String _backupPath;
  final OfflineRestoreReceipt receipt;
  final String _verified;
  bool _closed = false;
  bool _busy = false;
  bool _failed = false;
  bool _committed = false;

  static Future<String> _digest(File file) async {
    if (!DatabaseLocation._regular(file.path) || file.lengthSync() == 0) {
      throw StateError('Restore review snapshot is absent or empty');
    }
    return (await sha256.bind(file.openRead()).first).toString();
  }

  static String _hashText(String value) =>
      sha256.convert(utf8.encode(value)).toString();

  static String _readMarker(File file) {
    if (!DatabaseLocation._regular(file.path) || file.lengthSync() > 65536) {
      throw StateError('Restore review marker is absent or invalid');
    }
    return file.readAsStringSync();
  }

  static String _intent(String backup) =>
      jsonEncode({'version': 1, 'backupPath': backup});

  static String _verifiedData(
    String intent,
    String previous,
    String candidate,
  ) => jsonEncode({
    'version': 1,
    'intentSha256': _hashText(intent),
    'previousSha256': previous,
    'candidateSha256': candidate,
  });

  static String _confirmation(String verified) =>
      'VERIFY RESTORE ${_hashText(verified)}';

  static String _commitData(String verified) =>
      'restore-review-committed-v1\n${_hashText(verified)}\n';

  static String _readBackupPath(String intent) {
    final parsed = jsonDecode(intent);
    if (parsed is! Map<String, dynamic> ||
        parsed['backupPath'] is! String ||
        parsed['version'] != 1) {
      throw StateError('Invalid restore intent');
    }
    final backup = parsed['backupPath'] as String;
    if (_intent(backup) != intent) throw StateError('Invalid restore intent');
    return backup;
  }

  static void _requireDistinct(DatabaseLocation location, String backup) {
    if (location.reservesPath(backup) || !DatabaseLocation._regular(backup)) {
      throw StateError('Restore source is missing or reserved');
    }
    for (final protected in [location.legacyPath, location.path]) {
      if (DatabaseLocation._regular(protected) &&
          FileSystemEntity.identicalSync(backup, protected)) {
        throw StateError('Restore source aliases a protected database');
      }
    }
  }

  static Future<void> _validateIdle(String path) => Isolate.run(() {
    if (!DatabaseLocation._regular(path) || File(path).lengthSync() == 0) {
      throw StateError('Restore database is unavailable');
    }
    final hasSidecars = DatabaseLocation._sidecars(path);
    final db = DatabaseLocation._openSnapshotSource(path, hasSidecars);
    try {
      db.execute('PRAGMA query_only=ON');
      db.execute('BEGIN');
      try {
        DatabaseLocation._checkDb(db, finalSchema: true);
        DatabaseLocation._checkIdle(db);
      } finally {
        db.execute('ROLLBACK');
      }
    } finally {
      db.close();
    }
  });

  static Future<void> _requireMatchingSchema(
    String current,
    String backup,
  ) => Isolate.run(() {
    final first = DatabaseLocation._openSnapshotSource(
      current,
      DatabaseLocation._sidecars(current),
    );
    try {
      final second = DatabaseLocation._openSnapshotSource(
        backup,
        DatabaseLocation._sidecars(backup),
      );
      try {
        first.execute('PRAGMA query_only=ON');
        second.execute('PRAGMA query_only=ON');
        DatabaseLocation._compareQuery(
          first,
          second,
          'SELECT type,name,tbl_name,sql FROM sqlite_schema ORDER BY type,name',
        );
      } finally {
        second.close();
      }
    } finally {
      first.close();
    }
  });

  static void _checkStageIdentities(
    DatabaseLocation location,
    _RestoreFiles files,
    String backup,
  ) {
    final paths = [
      location.path,
      backup,
      files.previous.path,
      files.candidate.path,
      if (DatabaseLocation._regular(location.legacyPath)) location.legacyPath,
    ];
    for (var i = 0; i < paths.length; i++) {
      if (!DatabaseLocation._regular(paths[i])) {
        throw StateError('Restore review file is missing');
      }
      for (var j = 0; j < i; j++) {
        if (FileSystemEntity.identicalSync(paths[i], paths[j])) {
          throw StateError('Restore review file aliases another database');
        }
      }
    }
  }

  static Future<void> _copy(
    String source,
    String target, {
    required bool create,
  }) => Isolate.run(
    () => DatabaseLocation._snapshotFiles(
      source,
      target,
      create: create,
      requireIdle: true,
    ),
  );

  static Future<OfflineRestoreReview> prepare({
    required String legacyPath,
    required String durablePath,
    required String backupPath,
  }) async {
    final location = await DatabaseLocation._prepare(
      legacyPath: legacyPath,
      durablePath: durablePath,
      requireInitialized: true,
    );
    try {
      final backup = DatabaseLocation._canonical(backupPath);
      _requireDistinct(location, backup);
      final files = _RestoreFiles(location.path);
      // Invalid sources and active/leased work refuse without leaving a
      // restore intent. After intent publication, any failure is review-only.
      await _validateIdle(location.path);
      await _validateIdle(backup);
      await _requireMatchingSchema(location.path, backup);
      if (files.anyArtifact()) {
        throw StateError('Restore review already exists');
      }
      final intent = _intent(backup);
      await DatabaseLocation._writeNew(files.intent, intent);
      await _copy(location.path, files.previous.path, create: true);
      await _copy(backup, files.candidate.path, create: true);
      files.checkNoStagedSidecars();
      _checkStageIdentities(location, files, backup);
      await _requireMatchingSchema(files.previous.path, files.candidate.path);
      final previous = await _digest(files.previous);
      final candidate = await _digest(files.candidate);
      final verified = _verifiedData(intent, previous, candidate);
      await DatabaseLocation._writeNew(files.verified, verified);
      final receipt = OfflineRestoreReceipt._(
        previousSha256: previous,
        candidateSha256: candidate,
        confirmationText: _confirmation(verified),
      );
      return OfflineRestoreReview._(location, files, backup, receipt, verified);
    } catch (_) {
      await location.close();
      rethrow;
    }
  }

  Future<void> _reverify() async {
    _requireDistinct(_location, _backupPath);
    final intent = _readMarker(_files.intent);
    if (_readBackupPath(intent) != _backupPath ||
        _readMarker(_files.verified) != _verified) {
      throw StateError('Restore review identity changed');
    }
    _files.checkNoStagedSidecars();
    _checkStageIdentities(_location, _files, _backupPath);
    await _requireMatchingSchema(_files.previous.path, _files.candidate.path);
    // Compare logical rows again while both application locks are held.
    // Do not trust only the earlier file hashes or header metadata.
    await _copy(_location.path, _files.previous.path, create: false);
    await _copy(_backupPath, _files.candidate.path, create: false);
    _files.checkNoStagedSidecars();
    final actual = _verifiedData(
      intent,
      await _digest(_files.previous),
      await _digest(_files.candidate),
    );
    if (actual != _verified) {
      throw StateError('Restore review snapshot changed');
    }
  }

  /// Publish a review receipt, never the live database. An exact confirmation
  /// binds this action to the two validated immutable snapshots.
  Future<void> commitReview({required String confirmation}) async {
    if (_closed || _busy || _failed || _committed) {
      throw StateError('Restore review unavailable');
    }
    if (confirmation != receipt.confirmationText) {
      throw StateError('Restore review confirmation does not match');
    }
    _busy = true;
    try {
      if (DatabaseLocation._regular(_files.committed.path)) {
        throw StateError('Restore review commit marker already exists');
      }
      await _reverify();
      await DatabaseLocation._writeNew(
        _files.committed,
        _commitData(_verified),
      );
      _committed = true;
    } catch (_) {
      _failed = true;
      rethrow;
    } finally {
      _busy = false;
    }
  }

  /// Read-only recognition of a completely committed review after restart.
  /// This never selects a new live file: ordinary app startup remains held.
  static Future<OfflineRestoreReceipt> inspectCommitted({
    required String legacyPath,
    required String durablePath,
  }) async {
    final location = await DatabaseLocation._prepare(
      legacyPath: legacyPath,
      durablePath: durablePath,
      requireInitialized: true,
      allowRestoreReview: true,
    );
    try {
      final files = _RestoreFiles(location.path);
      final intent = _readMarker(files.intent);
      final backup = _readBackupPath(intent);
      final verified = _readMarker(files.verified);
      files.checkNoStagedSidecars();
      final previous = await _digest(files.previous);
      final candidate = await _digest(files.candidate);
      if (_verifiedData(intent, previous, candidate) != verified ||
          _readMarker(files.committed) != _commitData(verified)) {
        throw StateError('Restore review is incomplete or changed');
      }
      final receipt = OfflineRestoreReceipt._(
        previousSha256: previous,
        candidateSha256: candidate,
        confirmationText: _confirmation(verified),
      );
      final session = OfflineRestoreReview._(
        location,
        files,
        backup,
        receipt,
        verified,
      );
      await session._reverify();
      return receipt;
    } finally {
      await location.close();
    }
  }

  Future<void> close() async {
    if (_closed) return;
    if (_busy) throw StateError('Restore review operation in progress');
    _closed = true;
    await _location.close();
  }
}
