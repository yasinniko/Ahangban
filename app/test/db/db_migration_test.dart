import 'dart:io';

import 'package:app/db/app_database.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

void main() {
  group('Database Migration Tests', () {
    late Directory tempDir;
    late String sourcePath;
    late String destPath;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp(
        'ahangban_migration_test_',
      );
      sourcePath = p.join(tempDir.path, 'source_db.sqlite');
      destPath = p.join(tempDir.path, 'dest_db.sqlite');
    });

    tearDown(() async {
      if (tempDir.existsSync()) {
        tempDir.deleteSync(recursive: true);
      }
    });

    test('(الف) مبدأ وجود دارد و مقصد نه', () {
      File(sourcePath).writeAsStringSync('dummy_db_content');

      final migrated = AppDatabase.migrateOldDatabaseIfNeeded(
        destPath,
        candidateOldPaths: [sourcePath],
      );

      expect(migrated, isTrue);
      expect(File(destPath).existsSync(), isTrue);
      expect(File(destPath).readAsStringSync(), 'dummy_db_content');
      expect(
        File(sourcePath).existsSync(),
        isTrue,
      ); // Source should remain untouched
    });

    test('(ب) مقصد از قبل وجود دارد', () {
      File(sourcePath).writeAsStringSync('dummy_source_content');
      File(destPath).writeAsStringSync('existing_dest_content');

      final migrated = AppDatabase.migrateOldDatabaseIfNeeded(
        destPath,
        candidateOldPaths: [sourcePath],
      );

      expect(migrated, isFalse);
      expect(File(destPath).readAsStringSync(), 'existing_dest_content');
    });

    test(
      'Schema v7 includes artistName and albumTitle nullable columns',
      () async {
        final db = AppDatabase.forTesting(NativeDatabase.memory());
        expect(db.schemaVersion, 7);

        final song = SongRecord(
          id: 'song_v6',
          filePath: '/music/v6_track.mp3',
          title: 'Legacy Title',
          albumId: null,
          artistId: null,
          artistName: null,
          albumTitle: null,
          trackNumber: 1,
          discNumber: null,
          durationMs: 180000,
          year: 2022,
          genre: 'Pop',
          acousticFingerprintId: null,
          lastScannedAt: DateTime.now(),
        );

        await db.into(db.songRecords).insert(song);

        final row = await (db.select(
          db.songRecords,
        )..where((t) => t.id.equals('song_v6'))).getSingle();
        expect(row.title, 'Legacy Title');
        expect(row.artistName, isNull);
        expect(row.albumTitle, isNull);

        await db.close();
      },
    );

    test('(ج) مبدأ دارای wal و shm', () {
      File(sourcePath).writeAsStringSync('dummy_db');
      File('$sourcePath-wal').writeAsStringSync('dummy_wal');
      File('$sourcePath-shm').writeAsStringSync('dummy_shm');

      final migrated = AppDatabase.migrateOldDatabaseIfNeeded(
        destPath,
        candidateOldPaths: [sourcePath],
      );

      expect(migrated, isTrue);
      expect(File(destPath).readAsStringSync(), 'dummy_db');
      expect(File('$destPath-wal').readAsStringSync(), 'dummy_wal');
      expect(File('$destPath-shm').readAsStringSync(), 'dummy_shm');
    });

    test('(د) خطای عمدی در کپی wal یا shm', () {
      File(sourcePath).writeAsStringSync('dummy_db');
      File('$sourcePath-wal').writeAsStringSync('dummy_wal');
      File('$sourcePath-shm').writeAsStringSync('dummy_shm');

      // Create a directory at the destination WAL path to force copySync to fail
      Directory('$destPath-wal').createSync(recursive: true);

      final migrated = AppDatabase.migrateOldDatabaseIfNeeded(
        destPath,
        candidateOldPaths: [sourcePath],
      );

      expect(migrated, isFalse);
      expect(
        File(destPath).existsSync(),
        isFalse,
      ); // Main file should be cleaned up
    });

    test('(هـ) بعد از مهاجرت مبدأ دست‌نخورده است', () {
      File(sourcePath).writeAsStringSync('dummy_db');
      final originalModTime = File(sourcePath).lastModifiedSync();

      AppDatabase.migrateOldDatabaseIfNeeded(
        destPath,
        candidateOldPaths: [sourcePath],
      );

      expect(File(sourcePath).existsSync(), isTrue);
      expect(File(sourcePath).lastModifiedSync(), originalModTime);
    });

    test('(ز) wal با موفقیت تغییر نام می‌یابد ولی shm شکست می‌خورد', () {
      File(sourcePath).writeAsStringSync('dummy_db');
      File('$sourcePath-wal').writeAsStringSync('dummy_wal');
      File('$sourcePath-shm').writeAsStringSync('dummy_shm');

      // Create a directory at the destination SHM path to force copySync or renameSync to fail
      Directory('$destPath-shm').createSync(recursive: true);

      final migrated = AppDatabase.migrateOldDatabaseIfNeeded(
        destPath,
        candidateOldPaths: [sourcePath],
      );

      expect(migrated, isFalse);
      expect(File(destPath).existsSync(), isFalse);
      expect(File('$destPath-wal').existsSync(), isFalse);
    });

    test('(ح) پس از شکست (د)، مانع را بردار و دوباره مهاجرت کن', () {
      File(sourcePath).writeAsStringSync('dummy_db');
      File('$sourcePath-wal').writeAsStringSync('dummy_wal');

      // 1. Fail it
      final walBlocker = Directory('$destPath-wal')
        ..createSync(recursive: true);
      var migrated = AppDatabase.migrateOldDatabaseIfNeeded(
        destPath,
        candidateOldPaths: [sourcePath],
      );
      expect(migrated, isFalse);
      expect(File(destPath).existsSync(), isFalse);

      // 2. Remove block
      walBlocker.deleteSync();

      // 3. Retry
      migrated = AppDatabase.migrateOldDatabaseIfNeeded(
        destPath,
        candidateOldPaths: [sourcePath],
      );
      expect(migrated, isTrue);
      expect(File(destPath).existsSync(), isTrue);
      expect(File('$destPath-wal').existsSync(), isTrue);
      expect(File('$destPath.migrating').existsSync(), isFalse);
      expect(File('$destPath-wal.migrating').existsSync(), isFalse);
    });

    test('(ط) مهاجرت موفق: هیچ .migrating نماند', () {
      File(sourcePath).writeAsStringSync('dummy_db');
      File('$sourcePath-wal').writeAsStringSync('dummy_wal');
      File('$sourcePath-shm').writeAsStringSync('dummy_shm');

      final migrated = AppDatabase.migrateOldDatabaseIfNeeded(
        destPath,
        candidateOldPaths: [sourcePath],
      );

      expect(migrated, isTrue);
      expect(File('$destPath.migrating').existsSync(), isFalse);
      expect(File('$destPath-wal.migrating').existsSync(), isFalse);
      expect(File('$destPath-shm.migrating').existsSync(), isFalse);
    });

    test('(ی) فایل .migrating قدیمی از اجرای قبلی در ابتدا پاک شود', () {
      File(sourcePath).writeAsStringSync('dummy_db');

      File('$destPath.migrating').writeAsStringSync('stale_data');
      File('$destPath-wal.migrating').writeAsStringSync('stale_wal');

      final migrated = AppDatabase.migrateOldDatabaseIfNeeded(
        destPath,
        candidateOldPaths: [sourcePath],
      );

      expect(migrated, isTrue);
      expect(File(destPath).readAsStringSync(), 'dummy_db');
      expect(File('$destPath.migrating').existsSync(), isFalse);
      expect(File('$destPath-wal.migrating').existsSync(), isFalse);
    });
  });
}
