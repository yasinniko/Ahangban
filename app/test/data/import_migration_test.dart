import 'dart:io';

import 'package:app/db/app_database.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

void main() {
  test(
    'exact baseline v6 upgrades additively, preserves every original row',
    () async {
      final dir = await Directory.systemTemp.createTemp('ahangban_migration_');
      final f = File('${dir.path}/v6.sqlite');
      final old = sqlite3.open(f.path);
      old.execute(
        File('test/fixtures/schema-v6-4e8861.sql').readAsStringSync(),
      );
      old.execute('''
      INSERT INTO app_metas(key,value) VALUES ('sample','existing');
      INSERT INTO job_records(id,type,status,created_at,payload_json) VALUES
        ('legacy','audioParse','completed',1760000000,'{"filePath":"/legacy.wav"}');
      INSERT INTO song_records(id,file_path,title,year) VALUES ('song','/legacy.wav','Legacy title',2020);
      INSERT INTO audio_analysis_records(song_id,analyzed_at) VALUES ('song',1760000000);
      INSERT INTO duplicate_group_records(id,match_strategy,created_at) VALUES ('group','sample',1760000000);
      INSERT INTO duplicate_group_member_records(group_id,song_id) VALUES ('group','song');
      INSERT INTO corrupted_file_records(id,file_path,reasons_json,detected_at,ignored)
        VALUES ('corrupt','/synthetic.wav','[]',1760000000,1);
      INSERT INTO provider_response_caches(cache_key,provider_id,request_url,response_body,status_code,cached_at)
        VALUES ('cache','synthetic','https://example.invalid/','{}',200,1760000000);
    ''');
      final tables = old
          .select(
            "SELECT name FROM sqlite_master WHERE type='table' AND name NOT LIKE 'sqlite_%'",
          )
          .map((row) => row['name'] as String)
          .toList();
      expect(tables.length, 8);
      final snapshots = {
        for (final table in tables) table: old.select('SELECT * FROM "$table"'),
      };
      old.close();
      final db = AppDatabase.forTesting(NativeDatabase(f));
      try {
        final job = await db.select(db.jobRecords).getSingle();
        final song = await db.select(db.songRecords).getSingle();
        expect(
          [
            job.id,
            job.status,
            job.payloadJson,
            job.leaseToken,
            job.importPathKey,
          ],
          ['legacy', 'completed', '{"filePath":"/legacy.wav"}', null, null],
        );
        expect(
          [song.id, song.title, song.year],
          ['song', 'Legacy title', 2020],
        );
        expect(await db.select(db.importSessionRecords).get(), isEmpty);
        expect(await db.select(db.importEntryRecords).get(), isEmpty);
        final indexes = await db
            .customSelect(
              "SELECT name FROM sqlite_master WHERE type='index' AND name='job_import_path_unique'",
            )
            .get();
        expect(indexes.length, 1);
        final version = await db
            .customSelect('PRAGMA user_version')
            .getSingle();
        expect(version.data.values.single, 7);
        // Every original column and all 8 sentinel rows must remain identical.
        await db.close();
        final upgraded = sqlite3.open(f.path);
        try {
          for (final table in tables) {
            final oldRows = snapshots[table]!;
            final projection = oldRows.columnNames
                .map((name) => '"$name"')
                .join(',');
            expect(
              upgraded
                  .select('SELECT $projection FROM "$table"')
                  .map((r) => r.values.toList())
                  .toList(),
              oldRows.map((r) => r.values.toList()).toList(),
              reason: table,
            );
          }
        } finally {
          upgraded.close();
        }
      } finally {
        await db.close();
        await dir.delete(recursive: true);
      }
    },
  );

  test('schema v1 migrates directly to v7 without duplicate columns', () async {
    final dir = await Directory.systemTemp.createTemp('ahangban_migration_v1_');
    final f = File('${dir.path}/v1.sqlite');
    final old = sqlite3.open(f.path);
    old.execute('''
      CREATE TABLE app_metas(id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, key TEXT NOT NULL UNIQUE,value TEXT NOT NULL);
      INSERT INTO app_metas(key,value) VALUES ('existing','preserved');
      PRAGMA user_version=1;
    ''');
    old.close();
    final db = AppDatabase.forTesting(NativeDatabase(f));
    try {
      expect((await db.select(db.appMetas).getSingle()).value, 'preserved');
      final jobs = await db
          .customSelect("PRAGMA table_info('job_records')")
          .get();
      expect(jobs.where((row) => row.data['name'] == 'lease_token').length, 1);
      final corrupt = await db
          .customSelect("PRAGMA table_info('corrupted_file_records')")
          .get();
      expect(corrupt.where((row) => row.data['name'] == 'ignored').length, 1);
      expect(await db.select(db.importSessionRecords).get(), isEmpty);
      expect(
        (await db.customSelect('PRAGMA user_version').getSingle())
            .data
            .values
            .single,
        7,
      );
    } finally {
      await db.close();
      await dir.delete(recursive: true);
    }
  });
}
