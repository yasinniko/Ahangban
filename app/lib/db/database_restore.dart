import 'dart:io';
import 'dart:isolate';

import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart';

/// A published pending directory is the restore journal. It lives beside the
/// live database so both rename steps stay on the same filesystem.
class DatabaseRestore {
  static const firstInstallMarker = 'ahangban-first-install-v1';

  static Future<void> stage(
    String source,
    String live,
    int maxVersion,
  ) => Isolate.run(
    () => _locked(live, (pending) {
      if (pending.existsSync()) {
        throw StateError('A database restore is already pending');
      }
      // The live file may not exist on a first install.  Resolving a missing
      // path throws, so compare canonical paths only for entities that exist
      // and fall back to normalized absolute paths otherwise.
      final sourcePath = _canonicalPath(source);
      final livePath = _canonicalPath(live);
      if (p.equals(sourcePath, livePath)) {
        throw const FormatException('Choose a backup, not the live database');
      }
      final work = pending.parent.createTempSync('.ahangban-restore-stage-');
      try {
        final ready = p.join(work.path, 'ready.sqlite');
        final input = sqlite3.open(source, mode: OpenMode.readOnly);
        try {
          input.execute('VACUUM INTO ?', [ready]);
        } finally {
          input.close();
        }
        _validate(ready, maxVersion);
        final staged = File(ready).openSync(mode: FileMode.append);
        try {
          staged.flushSync();
        } finally {
          staged.closeSync();
        }
        work.renameSync(pending.path);
      } finally {
        if (work.existsSync()) work.deleteSync(recursive: true);
      }
    }),
  );

  static Future<void> applyPending(String live, int maxVersion) => Isolate.run(
    () => _locked(live, (pending) {
      if (!pending.existsSync()) return;
      final ready = File(p.join(pending.path, 'ready.sqlite'));
      final previous = File(p.join(pending.path, 'previous.sqlite'));
      final firstInstall = File(p.join(pending.path, 'first-install.marker'));
      final current = File(live);

      if (ready.existsSync()) {
        _validate(ready.path, maxVersion);
        if (!previous.existsSync()) {
          if (!current.existsSync()) {
            // First-install restore: there is no prior library to retain.
            // Publish a durable marker before promotion so replay can
            // distinguish this crash window from a damaged journal.
            firstInstall.writeAsStringSync(firstInstallMarker, flush: true);
            ready.renameSync(live);
            pending.renameSync(
              '$live.restore-saved-${DateTime.now().microsecondsSinceEpoch}',
            );
            return;
          }
          final db = sqlite3.open(live, mode: OpenMode.readWrite);
          try {
            // SQLite itself checkpoints and retires WAL/SHM. Switching modes
            // fails if another connection prevents exclusive access.
            final mode = db
                .select('PRAGMA journal_mode = DELETE')
                .single
                .values
                .single;
            if (mode != 'delete') throw StateError('Live database is busy');
          } finally {
            db.close();
          }
          current.renameSync(previous.path);
        } else if (current.existsSync()) {
          throw StateError(
            'Both live and previous databases exist during restore',
          );
        }
        ready.renameSync(live);
      }
      // If promotion completed but the final journal rename did not, this
      // is the replay of a first-install restore. There is intentionally no
      // previous.sqlite in that case; publish the completed journal now.
      if (!ready.existsSync() &&
          firstInstall.existsSync() &&
          firstInstall.readAsStringSync() == firstInstallMarker &&
          current.existsSync() &&
          !previous.existsSync()) {
        pending.renameSync(
          '$live.restore-saved-${DateTime.now().microsecondsSinceEpoch}',
        );
        return;
      }
      if (!current.existsSync() || !previous.existsSync()) {
        throw StateError('Database restore journal is incomplete');
      }

      // A crash after promotion leaves current + previous and no ready file.
      // Preserve the previous library and mark the restore as finished.
      pending.renameSync(
        '$live.restore-saved-${DateTime.now().microsecondsSinceEpoch}',
      );
    }),
  );

  static void _validate(String path, int maxVersion) {
    final db = sqlite3.open(path, mode: OpenMode.readOnly);
    try {
      final version =
          db.select('PRAGMA user_version').single.values.single as int;
      if (version < 1 || version > maxVersion) {
        throw FormatException('Unsupported Ahangban database schema: $version');
      }
      final expected = <String, Set<String>>{
        'app_metas': {'id', 'key', 'value'},
        if (version >= 2) 'job_records': {'id', 'type', 'status'},
        if (version >= 3)
          'song_records': {
            'id',
            'title',
            'file_path',
            if (version >= 7) ...{'artist_name', 'album_title'},
          },
        if (version >= 4) 'provider_response_caches': {},
        if (version >= 5) ...{
          'audio_analysis_records': {},
          'duplicate_group_records': {},
          'duplicate_group_member_records': {},
          'corrupted_file_records': {if (version >= 6) 'ignored'},
        },
      };
      for (final entry in expected.entries) {
        final columns = db
            .select('PRAGMA table_info(${entry.key})')
            .map((row) => row['name'])
            .toSet();
        if (columns.isEmpty || !columns.containsAll(entry.value)) {
          throw const FormatException('The backup is not an Ahangban database');
        }
      }
      final integrity = db.select('PRAGMA integrity_check');
      if (integrity.length != 1 || integrity.single.values.single != 'ok') {
        throw const FormatException('SQLite integrity check failed');
      }
    } finally {
      db.close();
    }
  }

  static String _canonicalPath(String path) {
    final absolute = p.normalize(p.absolute(path));
    final entity = File(absolute);
    if (entity.existsSync()) {
      try {
        return p.normalize(entity.resolveSymbolicLinksSync());
      } on FileSystemException {
        // A path can disappear between existsSync and resolution. The
        // normalized absolute path remains safe for the equality check.
      }
    }
    return absolute;
  }

  static void _locked(String live, void Function(Directory pending) action) {
    final lock = File('$live.restore.lock').openSync(mode: FileMode.append);
    try {
      lock.lockSync(FileLock.exclusive);
      action(Directory('$live.restore-pending'));
    } finally {
      lock.closeSync();
    }
  }
}
