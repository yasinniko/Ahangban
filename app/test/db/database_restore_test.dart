import 'dart:io';

import 'package:app/db/database_restore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart';

void main() {
  late Directory directory;
  late String live;
  late String backup;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('ahangban-restore-test-');
    live = p.join(directory.path, 'live.sqlite');
    backup = p.join(directory.path, 'backup.sqlite');
    createDatabase(live, 'original');
    createDatabase(backup, 'پشتیبان');
  });

  tearDown(() => directory.delete(recursive: true));

  test(
    'stages a snapshot and retains previous database after restart',
    () async {
      await DatabaseRestore.stage(backup, live, 7);
      expect(readValue(live), 'original');
      await File(backup).delete();

      await DatabaseRestore.applyPending(live, 7);
      expect(readValue(live), 'پشتیبان');
      final saved = directory.listSync().whereType<Directory>().single;
      expect(readValue(p.join(saved.path, 'previous.sqlite')), 'original');

      await DatabaseRestore.applyPending(live, 7);
      expect(readValue(live), 'پشتیبان');
    },
  );

  test('rejects the active database and unrelated SQLite files', () async {
    await expectLater(
      DatabaseRestore.stage(live, live, 7),
      throwsFormatException,
    );
    final unrelated = p.join(directory.path, 'unrelated.sqlite');
    final db = sqlite3.open(unrelated);
    db.execute('PRAGMA user_version = 7');
    db.close();

    await expectLater(
      DatabaseRestore.stage(unrelated, live, 7),
      throwsFormatException,
    );
    expect(readValue(live), 'original');
    expect(Directory('$live.restore-pending').existsSync(), isFalse);
  });

  test('recovers after the live database was moved aside', () async {
    await DatabaseRestore.stage(backup, live, 7);
    await File(live).rename(p.join('$live.restore-pending', 'previous.sqlite'));

    await DatabaseRestore.applyPending(live, 7);

    expect(readValue(live), 'پشتیبان');
    final saved = directory.listSync().whereType<Directory>().single;
    expect(readValue(p.join(saved.path, 'previous.sqlite')), 'original');
  });

  test(
    'promotes a staged backup on first install without a live database',
    () async {
      await File(live).delete();

      await DatabaseRestore.stage(backup, live, 7);
      await DatabaseRestore.applyPending(live, 7);

      expect(readValue(live), 'پشتیبان');
      expect(
        directory.listSync().whereType<Directory>().where(
          (entry) => entry.path.contains('restore-saved-'),
        ),
        isNotEmpty,
      );
    },
  );

  test(
    'replays a first-install promotion interrupted before journal cleanup',
    () async {
      await File(live).delete();
      await DatabaseRestore.stage(backup, live, 7);

      // Simulate the crash window after ready.sqlite was promoted.
      final pending = Directory('$live.restore-pending');
      await File(
        p.join(pending.path, 'first-install.marker'),
      ).writeAsString('ahangban-first-install-v1');
      await File(p.join(pending.path, 'ready.sqlite')).rename(live);
      await DatabaseRestore.applyPending(live, 7);

      expect(readValue(live), 'پشتیبان');
      expect(Directory('$live.restore-pending').existsSync(), isFalse);
    },
  );

  test(
    'rejects a pending folder that mimics first-install completion',
    () async {
      await File(live).delete();
      final pending = Directory('$live.restore-pending')..createSync();
      await File(p.join(pending.path, 'not-a-ready-file')).writeAsString('bad');

      await expectLater(
        DatabaseRestore.applyPending(live, 7),
        throwsStateError,
      );
      expect(pending.existsSync(), isTrue);
    },
  );
}

void createDatabase(String path, String value) {
  final db = sqlite3.open(path);
  try {
    db.execute('PRAGMA user_version = 1');
    db.execute(
      'CREATE TABLE app_metas(id INTEGER PRIMARY KEY, key TEXT, value TEXT)',
    );
    db.execute('INSERT INTO app_metas VALUES (1, ?, ?)', ['test', value]);
  } finally {
    db.close();
  }
}

String readValue(String path) {
  final db = sqlite3.open(path, mode: OpenMode.readOnly);
  try {
    return db.select('SELECT value FROM app_metas').single['value'] as String;
  } finally {
    db.close();
  }
}
