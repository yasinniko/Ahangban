import 'dart:io';

import 'package:app/db/app_database.dart';
import 'package:app/db/database_location.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart';

void main() {
  late Directory root;
  late String legacy, durable;
  Future<DatabaseLocation> prepare() =>
      DatabaseLocation.prepare(legacyPath: legacy, durablePath: durable);

  Future<void> makeSchema(String path) async {
    final db = AppDatabase.forTesting(NativeDatabase(File(path)));
    try {
      await db.customSelect('SELECT 1').get();
    } finally {
      await db.close();
    }
  }

  setUp(() async {
    root = await Directory.systemTemp.createTemp('ahangban_location_');
    final old = await Directory(p.join(root.path, 'legacy')).create();
    final current = await Directory(p.join(root.path, 'durable')).create();
    legacy = p.join(old.path, 'library.sqlite');
    durable = p.join(current.path, 'library.sqlite');
  });

  tearDown(() async => root.delete(recursive: true));

  test(
    'fresh setup requires explicit activation, completion and durable reopen',
    () async {
      final pending = await prepare();
      try {
        expect(pending.mode, DatabaseStartupMode.confirmFresh);
        expect(pending.activated, isFalse);
        expect(File(durable).existsSync(), isFalse);
        expect(pending.reservesPath(legacy), isTrue);
        expect(pending.reservesPath('$durable-wal'), isTrue);
        expect(pending.reservesPath('$durable.location-intent'), isTrue);
        expect(
          pending.reservesPath(p.join(root.path, 'export.sqlite')),
          isFalse,
        );
      } finally {
        await pending.close();
      }
    },
  );

  test(
    'fresh explicit confirmation creates schema, completion survives reopen',
    () async {
      final pending = await prepare();
      try {
        await pending.activate();
        expect(pending.activated, isTrue);
        await makeSchema(durable);
        await pending.completeInitialization();
      } finally {
        await pending.close();
      }
      final reopened = await prepare();
      try {
        expect(reopened.mode, DatabaseStartupMode.ready);
        expect(reopened.activated, isTrue);
        expect(File(legacy).existsSync(), isFalse);
      } finally {
        await reopened.close();
      }
    },
  );

  test(
    'double activation is fenced and missing completion is not replayed',
    () async {
      final pending = await prepare();
      final first = pending.activate();
      await expectLater(pending.activate(), throwsStateError);
      await first;
      await expectLater(pending.completeInitialization(), throwsStateError);
      await pending.close();
      await expectLater(prepare(), throwsStateError);
    },
  );

  test(
    'logical migration preserves committed WAL and complete exact library rows',
    () async {
      await makeSchema(legacy);
      final writer = sqlite3.open(legacy);
      try {
        writer.execute('PRAGMA journal_mode=WAL');
        writer.execute('PRAGMA wal_autocheckpoint=0');
        writer.execute("INSERT INTO app_metas(key,value) VALUES('phase','9')");
        writer.execute(
          "INSERT INTO song_records(id,file_path,title) VALUES('s1','synthetic/s1.mp3','synthetic')",
        );
        writer.execute(
          "INSERT INTO import_session_records(id,root_path,state,total,discovered,queued,processed,scan_complete,created_at,updated_at) VALUES('session','synthetic','completed',1,1,1,1,1,100,100)",
        );
        writer.execute(
          "INSERT INTO job_records(id,type,status,created_at,import_session_id,import_path_key) VALUES('j1','audioParse','completed',100,'session','synthetic/s1.mp3')",
        );
        final before = File(legacy).readAsBytesSync();
        final walBefore = File('$legacy-wal').readAsBytesSync();
        expect(walBefore, isNotEmpty);

        final pending = await prepare();
        try {
          expect(pending.mode, DatabaseStartupMode.confirmMigration);
          expect(pending.activated, isFalse);
          final copied = sqlite3.open(durable, mode: OpenMode.readOnly);
          try {
            expect(
              copied.select('SELECT value FROM app_metas').single['value'],
              '9',
            );
            expect(
              copied
                  .select('SELECT count(*) AS n FROM song_records')
                  .single['n'],
              1,
            );
            expect(
              copied
                  .select('SELECT processed FROM import_session_records')
                  .single['processed'],
              1,
            );
            expect(
              copied.select('SELECT status FROM job_records').single['status'],
              'completed',
            );
          } finally {
            copied.close();
          }
          await pending.activate();
          await pending.completeInitialization();
        } finally {
          await pending.close();
        }
        expect(File(legacy).readAsBytesSync(), before);
        expect(File('$legacy-wal').readAsBytesSync(), walBefore);

        final live = sqlite3.open(durable);
        try {
          live.execute("UPDATE app_metas SET value='10' WHERE key='phase'");
        } finally {
          live.close();
        }
        final reopened = await prepare();
        try {
          expect(reopened.mode, DatabaseStartupMode.ready);
          final read = sqlite3.open(durable, mode: OpenMode.readOnly);
          try {
            expect(
              read.select('SELECT value FROM app_metas').single['value'],
              '10',
            );
          } finally {
            read.close();
          }
        } finally {
          await reopened.close();
        }
        expect(
          writer.select('SELECT value FROM app_metas').single['value'],
          '9',
        );
      } finally {
        writer.close();
      }
    },
  );

  test('clean WAL-mode source creates no legacy sidecars', () async {
    await makeSchema(legacy);
    final writer = sqlite3.open(legacy);
    writer.execute('PRAGMA journal_mode=WAL');
    writer.execute("INSERT INTO app_metas(key,value) VALUES('phase','7')");
    writer.close();
    expect(File('$legacy-wal').existsSync(), isFalse);
    final before = File(legacy).readAsBytesSync();
    final pending = await prepare();
    try {
      expect(pending.mode, DatabaseStartupMode.confirmMigration);
      expect(File(legacy).readAsBytesSync(), before);
      expect(File('$legacy-wal').existsSync(), isFalse);
      expect(File('$legacy-shm').existsSync(), isFalse);
    } finally {
      await pending.close();
    }
  });

  test('schema 6 relocates before actual Drift upgrade to 7', () async {
    final old = sqlite3.open(legacy);
    old.execute(File('test/fixtures/schema-v6-4e8861.sql').readAsStringSync());
    old.execute("INSERT INTO app_metas(key,value) VALUES('phase','6')");
    old.close();
    final before = File(legacy).readAsBytesSync();
    final pending = await prepare();
    try {
      await pending.activate();
      await makeSchema(durable);
      await pending.completeInitialization();
      final live = sqlite3.open(durable, mode: OpenMode.readOnly);
      try {
        expect(live.select('PRAGMA user_version').single.columnAt(0), 7);
        expect(live.select('SELECT value FROM app_metas').single['value'], '6');
      } finally {
        live.close();
      }
      expect(File(legacy).readAsBytesSync(), before);
    } finally {
      await pending.close();
    }
  });

  test(
    'declined verified copy is rechecked; changed copy is not activated',
    () async {
      await makeSchema(legacy);
      final first = await prepare();
      expect(first.mode, DatabaseStartupMode.confirmMigration);
      await first.close();
      final again = await prepare();
      expect(again.mode, DatabaseStartupMode.confirmMigration);
      await again.close();
      final changed = sqlite3.open(durable);
      changed.execute(
        "INSERT INTO app_metas(key,value) VALUES('extra','changed')",
      );
      changed.close();
      final before = File(durable).readAsBytesSync();
      await expectLater(prepare(), throwsStateError);
      expect(File(durable).readAsBytesSync(), before);
    },
  );

  test('legacy changed after verification cannot be activated', () async {
    await makeSchema(legacy);
    final pending = await prepare();
    try {
      final source = sqlite3.open(legacy);
      try {
        source.execute(
          "INSERT INTO app_metas(key,value) VALUES('changed','yes')",
        );
      } finally {
        source.close();
      }
      final before = File(durable).readAsBytesSync();
      await expectLater(pending.activate(), throwsStateError);
      expect(pending.activated, isFalse);
      expect(File(durable).readAsBytesSync(), before);
    } finally {
      await pending.close();
    }
  });

  test('existing destination without marker is never overwritten', () async {
    await makeSchema(legacy);
    await File(durable).writeAsBytes([1, 2, 3]);
    await expectLater(prepare(), throwsStateError);
    expect(File(durable).readAsBytesSync(), [1, 2, 3]);
  });

  test(
    'a linked durable destination is never followed or overwritten',
    () async {
      await makeSchema(legacy);
      final before = File(legacy).readAsBytesSync();
      await Link(durable).create(legacy);
      await expectLater(prepare(), throwsStateError);
      expect(File(legacy).readAsBytesSync(), before);
      expect(await Link(durable).target(), legacy);
    },
    skip: Platform.isWindows ? 'Windows symlink privileges vary' : false,
  );

  test('orphan sidecar and corrupt legacy refuse blank fallback', () async {
    await File('$legacy-wal').writeAsBytes([1]);
    await expectLater(prepare(), throwsStateError);
    expect(File(durable).existsSync(), isFalse);
    expect(File('$legacy-wal').readAsBytesSync(), [1]);
  });

  test(
    'corrupt legacy is untouched and subsequent startup stays blocked',
    () async {
      await File(legacy).writeAsBytes([1, 2, 3]);
      await expectLater(prepare(), throwsA(anything));
      expect(File(legacy).readAsBytesSync(), [1, 2, 3]);
      expect(File(durable).existsSync(), isFalse);
      await expectLater(prepare(), throwsStateError);
    },
  );

  test('activated but incomplete initialization cannot be replayed', () async {
    await makeSchema(legacy);
    final pending = await prepare();
    await pending.activate();
    await pending.close();
    final before = File(durable).readAsBytesSync();
    await expectLater(prepare(), throwsStateError);
    expect(File(durable).readAsBytesSync(), before);
    expect(File(legacy).existsSync(), isTrue);
  });

  test('missing completed database cannot start a new empty library', () async {
    final pending = await prepare();
    await pending.activate();
    await makeSchema(durable);
    await pending.completeInitialization();
    await pending.close();
    // Synthetic only: simulate accidental removal of the completed file.
    await File(durable).delete();
    await expectLater(prepare(), throwsStateError);
    expect(File(durable).existsSync(), isFalse);
  });

  test(
    'changed temporary path after completion is not silently adopted',
    () async {
      final pending = await prepare();
      await pending.activate();
      await makeSchema(durable);
      await pending.completeInitialization();
      await pending.close();
      final other = p.join(root.path, 'scratch.sqlite');
      await makeSchema(other);
      final before = File(durable).readAsBytesSync();
      await expectLater(
        DatabaseLocation.prepare(legacyPath: other, durablePath: durable),
        throwsStateError,
      );
      expect(File(durable).readAsBytesSync(), before);
      expect(File(other).existsSync(), isTrue);
    },
  );

  for (final oldLock in [true, false]) {
    test(
      '${oldLock ? 'Legacy' : 'Durable'} process lock precludes migration',
      () async {
        final lockPath = oldLock ? legacy : durable;
        final child = await Process.start('python3', [
          '-c',
          "import fcntl,sys; f=open(sys.argv[1],'a'); fcntl.lockf(f,fcntl.LOCK_EX|fcntl.LOCK_NB); print('locked',flush=True); sys.stdin.read()",
          '$lockPath.lock',
        ]);
        try {
          final first = await child.stdout.first;
          expect(String.fromCharCodes(first).trim(), 'locked');
          await expectLater(prepare(), throwsA(isA<FileSystemException>()));
          expect(File(durable).existsSync(), isFalse);
        } finally {
          await child.stdin.close();
          await child.exitCode;
        }
        // Failed durable acquisition must also release the old lock.
        final pending = await prepare();
        await pending.close();
      },
      skip: !Platform.isLinux ? 'Linux advisory lock helper only' : false,
    );
  }
}
