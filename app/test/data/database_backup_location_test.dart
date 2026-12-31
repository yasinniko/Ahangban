import 'dart:io';

import 'package:app/application/backup_database_use_case.dart';
import 'package:app/application/restore_database_use_case.dart';
import 'package:app/core/logging/app_logger.dart';
import 'package:app/db/app_database.dart';
import 'package:app/db/database_location.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

class _SilentLogger extends AppLoggerBase {
  @override
  void debug(String message, {Object? error, StackTrace? stackTrace}) {}
  @override
  void error(String message, {Object? error, StackTrace? stackTrace}) {}
  @override
  void performance(String message, {Duration? duration, Object? error}) {}
}

void main() {
  late Directory root;
  late AppDatabase db;
  setUp(() async {
    root = await Directory.systemTemp.createTemp('ahangban_backup_location_');
    db = AppDatabase.forTesting(NativeDatabase.memory());
  });
  tearDown(() async {
    await db.close();
    await root.delete(recursive: true);
  });

  test('existing backup destination is never deleted or overwritten', () async {
    final dest = File(p.join(root.path, 'existing.sqlite'));
    await dest.writeAsBytes([1, 2, 3]);
    final result = await BackupDatabaseUseCase(
      db,
      _SilentLogger(),
    ).call(destinationPath: dest.path).run();
    expect(result.isLeft(), isTrue);
    expect(await dest.readAsBytes(), [1, 2, 3]);
  });

  test(
    'dangling backup destination link is not followed',
    () async {
      final target = p.join(root.path, 'absent.sqlite');
      final dest = Link(p.join(root.path, 'backup.sqlite'));
      await dest.create(target);
      final result = await BackupDatabaseUseCase(
        db,
        _SilentLogger(),
      ).call(destinationPath: dest.path).run();
      expect(result.isLeft(), isTrue);
      expect(File(target).existsSync(), isFalse);
      expect(await dest.target(), target);
    },
    skip: Platform.isWindows ? 'Windows symlink privileges vary' : false,
  );

  test(
    'reserved missing live and legacy paths cannot become backups',
    () async {
      final old = await Directory(p.join(root.path, 'old')).create();
      final current = await Directory(p.join(root.path, 'current')).create();
      final legacy = p.join(old.path, 'library.sqlite');
      final durable = p.join(current.path, 'library.sqlite');
      final location = await DatabaseLocation.prepare(
        legacyPath: legacy,
        durablePath: durable,
      );
      try {
        final backup = BackupDatabaseUseCase.forTesting(
          db,
          _SilentLogger(),
          location.reservesPath,
        );
        for (final target in [
          legacy,
          durable,
          '$legacy-wal',
          '$durable.location-intent',
        ]) {
          final result = await backup.call(destinationPath: target).run();
          expect(result.isLeft(), isTrue);
          expect(File(target).existsSync(), isFalse);
        }
        final allowed = File(p.join(root.path, 'allowed.sqlite'));
        expect(
          (await backup.call(destinationPath: allowed.path).run()).isRight(),
          isTrue,
        );
        expect(allowed.lengthSync(), greaterThan(0));
      } finally {
        await location.close();
      }
    },
  );

  test(
    'restore requires offline review and does not close live database',
    () async {
      final result = await RestoreDatabaseUseCase(
        db,
        _SilentLogger(),
      ).call(backupPath: 'synthetic-unused.sqlite').run();
      expect(result.isLeft(), isTrue);
      expect(await db.customSelect('SELECT 1').get(), isNotEmpty);
    },
  );
}
