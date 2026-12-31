import 'dart:convert';
import 'dart:io';

import 'package:app/db/app_database.dart';
import 'package:app/db/database_location.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart';

void main() {
  late Directory root;
  late String legacy, live, backup;
  String artifact(String suffix) => '$live.restore-$suffix';

  Future<void> schema(String path) async {
    final db = AppDatabase.forTesting(NativeDatabase(File(path)));
    try {
      await db.customSelect('SELECT 1').get();
    } finally {
      await db.close();
    }
  }

  void sql(String path, String statement) {
    final db = sqlite3.open(path);
    try {
      db.execute(statement);
    } finally {
      db.close();
    }
  }

  String phase(String path) {
    final db = sqlite3.open(path, mode: OpenMode.readOnly);
    try {
      return db
              .select("SELECT value FROM app_metas WHERE key='phase'")
              .single['value']
          as String;
    } finally {
      db.close();
    }
  }

  Future<OfflineRestoreReview> plan({String? selected}) =>
      OfflineRestoreReview.prepare(
        legacyPath: legacy,
        durablePath: live,
        backupPath: selected ?? backup,
      );

  Future<OfflineRestoreReceipt> inspect() =>
      OfflineRestoreReview.inspectCommitted(
        legacyPath: legacy,
        durablePath: live,
      );

  Future<DatabaseLocation> normalStartup() =>
      DatabaseLocation.prepare(legacyPath: legacy, durablePath: live);

  setUp(() async {
    root = await Directory.systemTemp.createTemp('ahangban_restore_review_');
    final old = await Directory(p.join(root.path, 'legacy')).create();
    final current = await Directory(p.join(root.path, 'current')).create();
    final archive = await Directory(p.join(root.path, 'archive')).create();
    legacy = p.join(old.path, 'library.sqlite');
    live = p.join(current.path, 'library.sqlite');
    backup = p.join(archive.path, 'selected.sqlite');
    await schema(legacy);
    sql(legacy, "INSERT INTO app_metas(key,value) VALUES('phase','1')");
    final location = await normalStartup();
    try {
      await location.activate();
      await location.completeInitialization();
    } finally {
      await location.close();
    }
    sql(live, "UPDATE app_metas SET value='2' WHERE key='phase'");
    sql(
      live,
      "INSERT INTO song_records(id,file_path,title) VALUES('current','synthetic/current.mp3','Current')",
    );
    // Produce selected backup via the app's existing logical backup technology.
    final seed = p.join(archive.path, 'synthetic-seed.sqlite');
    await schema(seed);
    sql(seed, "INSERT INTO app_metas(key,value) VALUES('phase','3')");
    sql(
      seed,
      "INSERT INTO song_records(id,file_path,title) VALUES('backup','synthetic/backup.mp3','Backup')",
    );
    final writer = sqlite3.open(seed);
    try {
      writer.execute('VACUUM INTO ?', [backup]);
    } finally {
      writer.close();
    }
  });

  tearDown(() async => root.delete(recursive: true));

  test(
    'commit verified review preserves live, selected backup and legacy',
    () async {
      final oldBytes = File(legacy).readAsBytesSync();
      final currentBytes = File(live).readAsBytesSync();
      final archiveBytes = File(backup).readAsBytesSync();
      final review = await plan();
      try {
        expect(phase(artifact('current.sqlite')), '2');
        expect(phase(artifact('candidate.sqlite')), '3');
        expect(review.receipt.previousSha256, hasLength(64));
        expect(review.receipt.candidateSha256, hasLength(64));
        await expectLater(normalStartup(), throwsStateError);
        await expectLater(
          review.commitReview(confirmation: 'yes'),
          throwsStateError,
        );
        expect(File(artifact('committed')).existsSync(), isFalse);
        await review.commitReview(
          confirmation: review.receipt.confirmationText,
        );
        expect(File(artifact('committed')).existsSync(), isTrue);
        await expectLater(
          review.commitReview(confirmation: review.receipt.confirmationText),
          throwsStateError,
        );
      } finally {
        await review.close();
      }
      final receipt = await inspect();
      expect(receipt.previousSha256, review.receipt.previousSha256);
      expect(receipt.candidateSha256, review.receipt.candidateSha256);
      expect(File(legacy).readAsBytesSync(), oldBytes);
      expect(File(live).readAsBytesSync(), currentBytes);
      expect(File(backup).readAsBytesSync(), archiveBytes);
      expect(phase(live), '2'); // No active-generation handoff.
      expect(phase(artifact('candidate.sqlite')), '3');
      await expectLater(normalStartup(), throwsStateError);
      await expectLater(plan(), throwsStateError);
    },
  );

  test(
    'logical snapshots include committed WAL in current and selected backup',
    () async {
      final currentWriter = sqlite3.open(live);
      final backupWriter = sqlite3.open(backup);
      try {
        for (final db in [currentWriter, backupWriter]) {
          db.execute('PRAGMA journal_mode=WAL');
          db.execute('PRAGMA wal_autocheckpoint=0');
        }
        currentWriter.execute(
          "UPDATE app_metas SET value='22' WHERE key='phase'",
        );
        backupWriter.execute(
          "UPDATE app_metas SET value='33' WHERE key='phase'",
        );
        final mainBefore = File(live).readAsBytesSync();
        final walBefore = File('$live-wal').readAsBytesSync();
        final backupMain = File(backup).readAsBytesSync();
        final backupWal = File('$backup-wal').readAsBytesSync();
        final review = await plan();
        try {
          expect(phase(artifact('current.sqlite')), '22');
          expect(phase(artifact('candidate.sqlite')), '33');
          await review.commitReview(
            confirmation: review.receipt.confirmationText,
          );
        } finally {
          await review.close();
        }
        await inspect();
        expect(File(live).readAsBytesSync(), mainBefore);
        expect(File('$live-wal').readAsBytesSync(), walBefore);
        expect(File(backup).readAsBytesSync(), backupMain);
        expect(File('$backup-wal').readAsBytesSync(), backupWal);
      } finally {
        currentWriter.close();
        backupWriter.close();
      }
    },
  );

  test(
    'uninitialized durable location fails without migration side effects',
    () async {
      final uninitialized = p.join(root.path, 'new.sqlite');
      await expectLater(
        OfflineRestoreReview.prepare(
          legacyPath: legacy,
          durablePath: uninitialized,
          backupPath: backup,
        ),
        throwsStateError,
      );
      expect(File(uninitialized).existsSync(), isFalse);
      expect(File('$uninitialized.location-intent').existsSync(), isFalse);
    },
  );

  for (final sourceIsBackup in [false, true]) {
    for (final issue in [
      "INSERT INTO job_records(id,type,status,created_at) VALUES('active','audioParse','pending',1)",
      "INSERT INTO job_records(id,type,status,created_at,lease_token) VALUES('lease','audioParse','completed',1,'owned')",
      "INSERT INTO job_records(id,type,status,created_at,recovery_review) VALUES('review','undo','failed',1,1)",
      "INSERT INTO import_session_records(id,root_path,state,created_at,updated_at,scan_lease) VALUES('scan','synthetic','completed',1,1,'owned')",
    ]) {
      test(
        '${sourceIsBackup ? 'backup' : 'live'} refuses active/uncertain case ${issue.split('VALUES').last}',
        () async {
          sql(sourceIsBackup ? backup : live, issue);
          await expectLater(plan(), throwsStateError);
          expect(File(artifact('intent')).existsSync(), isFalse);
          expect(File(artifact('candidate.sqlite')).existsSync(), isFalse);
          final reopened = await normalStartup();
          await reopened.close();
        },
      );
    }
  }

  test(
    'incompatible schema and corrupt selected archive leave no intent',
    () async {
      sql(backup, 'ALTER TABLE song_records ADD COLUMN unexpected TEXT');
      await expectLater(plan(), throwsStateError);
      expect(File(artifact('intent')).existsSync(), isFalse);
      final corrupt = p.join(root.path, 'invalid.sqlite');
      File(corrupt).writeAsBytesSync([0, 1, 2]);
      await expectLater(plan(selected: corrupt), throwsA(anything));
      expect(File(artifact('intent')).existsSync(), isFalse);
    },
  );

  test(
    'older schema is held for separate compatibility qualification',
    () async {
      final older = p.join(root.path, 'schema6.sqlite');
      final db = sqlite3.open(older);
      try {
        db.execute(
          File('test/fixtures/schema-v6-4e8861.sql').readAsStringSync(),
        );
      } finally {
        db.close();
      }
      await expectLater(plan(selected: older), throwsStateError);
      expect(File(artifact('intent')).existsSync(), isFalse);
    },
  );

  test(
    'all absent review destinations are reserved from normal backup',
    () async {
      final location = await normalStartup();
      try {
        for (final suffix in [
          'intent',
          'current.sqlite',
          'current.sqlite-wal',
          'candidate.sqlite',
          'candidate.sqlite-shm',
          'verified',
          'committed',
        ]) {
          expect(location.reservesPath(artifact(suffix)), isTrue);
          expect(File(artifact(suffix)).existsSync(), isFalse);
        }
      } finally {
        await location.close();
      }
    },
  );

  test(
    'foreign key violation in selected backup rejects before intent',
    () async {
      sql(
        backup,
        "PRAGMA foreign_keys=OFF; INSERT INTO import_entry_records(session_id,path_key,file_path,disposition) VALUES('missing','x','synthetic','queued')",
      );
      await expectLater(plan(), throwsStateError);
      expect(File(artifact('intent')).existsSync(), isFalse);
    },
  );

  test('protected path and hardlink alias cannot be selected', () async {
    for (final path in [live, legacy, artifact('candidate.sqlite')]) {
      await expectLater(plan(selected: path), throwsStateError);
    }
    if (Platform.isLinux) {
      final alias = p.join(root.path, 'alias.sqlite');
      final link = await Process.run('ln', [live, alias]);
      expect(link.exitCode, 0);
      await expectLater(plan(selected: alias), throwsStateError);
    }
    expect(File(artifact('intent')).existsSync(), isFalse);
  });

  for (final altered in [
    'backup',
    'live',
    'candidate.sqlite',
    'current.sqlite',
  ]) {
    test(
      'stale or tampered $altered prevents commit without rewriting originals',
      () async {
        final review = await plan();
        try {
          final changed = switch (altered) {
            'backup' => backup,
            'live' => live,
            _ => artifact(altered),
          };
          sql(changed, "UPDATE app_metas SET value='999' WHERE key='phase'");
          final changedBytes = File(changed).readAsBytesSync();
          await expectLater(
            review.commitReview(confirmation: review.receipt.confirmationText),
            throwsStateError,
          );
          expect(File(artifact('committed')).existsSync(), isFalse);
          expect(File(changed).readAsBytesSync(), changedBytes);
          expect(phase(legacy), '1');
        } finally {
          await review.close();
        }
        await expectLater(inspect(), throwsStateError);
        await expectLater(normalStartup(), throwsStateError);
      },
    );
  }

  test('existing stage target refuses without overwrite', () async {
    final conflict = File(artifact('candidate.sqlite'))
      ..writeAsBytesSync([4, 5, 6]);
    await expectLater(plan(), throwsStateError);
    expect(conflict.readAsBytesSync(), [4, 5, 6]);
    expect(File(artifact('intent')).existsSync(), isFalse);
    expect(phase(live), '2');
  });

  test(
    'intent-only interruption and partial commit are never recognized',
    () async {
      File(artifact('intent')).writeAsStringSync('interrupted');
      await expectLater(inspect(), throwsA(anything));
      await expectLater(normalStartup(), throwsStateError);
      expect(phase(live), '2');
    },
  );

  test('valid intent with partial first snapshot requires review', () async {
    File(
      artifact('intent'),
    ).writeAsStringSync(jsonEncode({'version': 1, 'backupPath': backup}));
    final partial = File(artifact('current.sqlite'))..writeAsBytesSync([1, 2]);
    await expectLater(inspect(), throwsStateError);
    await expectLater(normalStartup(), throwsStateError);
    expect(partial.readAsBytesSync(), [1, 2]);
    expect(File(artifact('candidate.sqlite')).existsSync(), isFalse);
    expect(phase(live), '2');
  });

  test(
    'verified-only interruption is held, never automatically published',
    () async {
      final review = await plan();
      await review.close();
      expect(File(artifact('verified')).existsSync(), isTrue);
      expect(File(artifact('committed')).existsSync(), isFalse);
      await expectLater(inspect(), throwsStateError);
      await expectLater(normalStartup(), throwsStateError);
      expect(phase(live), '2');
    },
  );

  test('partial existing commit is not overwritten or accepted', () async {
    final review = await plan();
    try {
      final marker = File(artifact('committed'))..writeAsStringSync('partial');
      await expectLater(
        review.commitReview(confirmation: review.receipt.confirmationText),
        throwsStateError,
      );
      expect(marker.readAsStringSync(), 'partial');
    } finally {
      await review.close();
    }
    await expectLater(inspect(), throwsStateError);
    expect(phase(live), '2');
  });

  test(
    'post-commit candidate row tampering rejects the frozen receipt',
    () async {
      final review = await plan();
      try {
        await review.commitReview(
          confirmation: review.receipt.confirmationText,
        );
      } finally {
        await review.close();
      }
      sql(
        artifact('candidate.sqlite'),
        "UPDATE app_metas SET value='999' WHERE key='phase'",
      );
      await expectLater(inspect(), throwsStateError);
      expect(phase(live), '2');
      expect(phase(backup), '3');
    },
  );

  test('unexpected sidecars after commit refuse inspection', () async {
    final review = await plan();
    try {
      await review.commitReview(confirmation: review.receipt.confirmationText);
    } finally {
      await review.close();
    }
    File('${artifact('candidate.sqlite')}-wal').writeAsBytesSync([1]);
    await expectLater(inspect(), throwsStateError);
    expect(phase(live), '2');
  });

  test(
    'offline review actually holds both legacy and durable process locks',
    () async {
      final review = await plan();
      try {
        for (final target in [legacy, live]) {
          final contender = await Process.run('python3', [
            '-c',
            "import fcntl,sys; f=open(sys.argv[1],'a'); fcntl.lockf(f,fcntl.LOCK_EX|fcntl.LOCK_NB)",
            '$target.lock',
          ]);
          expect(contender.exitCode, isNot(0));
          expect(contender.stderr.toString(), contains('BlockingIOError'));
        }
      } finally {
        await review.close();
      }
      expect(phase(live), '2');
    },
    skip: !Platform.isLinux ? 'Linux OS advisory lock probe only' : false,
  );
}
