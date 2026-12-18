import 'dart:io';

import 'package:app/data/job_queue/file_operation_journal.dart';
import 'package:app/db/app_database.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

void main() {
  test(
    'quarantine inspection observes source and destination aliases',
    () async {
      final root = await Directory.systemTemp.createTemp(
        'ahangban-quarantine-',
      );
      addTearDown(() => root.delete(recursive: true));
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final source = File(p.join(root.path, 'source'))
        ..writeAsStringSync('source');
      final destination = File(p.join(root.path, 'destination'))
        ..writeAsStringSync('destination');
      final journal = FileOperationJournal(db);
      await journal.prepare('quarantine', {
        'sourcePath': source.path,
        'destinationPath': destination.path,
      });
      final inspection = await journal.inspect('quarantine');
      expect(inspection.paths.map((path) => path.path), [
        source.path,
        destination.path,
      ]);
      expect(inspection.paths.every((path) => path.sha256Hex != null), isTrue);
      expect(
        inspection.paths.first.sha256Hex,
        isNot(inspection.paths.last.sha256Hex),
      );
    },
  );
  test('inspection preserves both files and journal phase', () async {
    final root = await Directory.systemTemp.createTemp('ahangban-inspect-');
    addTearDown(() => root.delete(recursive: true));
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final before = File(p.join(root.path, 'before.wav'));
    final after = File(p.join(root.path, 'after.wav'));
    await before.writeAsString('abc');
    await after.writeAsString('different');
    final journal = FileOperationJournal(db);
    await journal.prepare('inspect', {
      'beforePath': before.path,
      'afterPath': after.path,
    });
    await journal.advance('inspect', FileOperationPhase.executing);
    final result = await journal.inspect('inspect');
    expect(result.phase, FileOperationPhase.executing);
    expect(
      result.paths.first.sha256Hex,
      'ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad',
    );
    expect(result.paths.last.sha256Hex, isNot(result.paths.first.sha256Hex));
    expect(await before.readAsString(), 'abc');
    expect(await after.readAsString(), 'different');
    expect(await journal.interrupted(), ['inspect']);
  });

  test(
    'matching published copy and conflicting destination remain untouched',
    () async {
      final root = await Directory.systemTemp.createTemp('ahangban-recovery-');
      addTearDown(() => root.delete(recursive: true));
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final source = File(p.join(root.path, 'source'));
      final target = File(p.join(root.path, 'target'));
      await source.writeAsString('same');
      await target.writeAsString('same');
      final journal = FileOperationJournal(db);
      await journal.prepare('move', {
        'beforePath': source.path,
        'afterPath': target.path,
      });
      await journal.advance('move', FileOperationPhase.executing);
      final matching = await journal.inspect('move');
      expect(matching.paths.first.sha256Hex, matching.paths.last.sha256Hex);
      await target.writeAsString('collision');
      final collision = await journal.inspect('move');
      expect(
        collision.paths.first.sha256Hex,
        isNot(collision.paths.last.sha256Hex),
      );
      expect(collision.phase, FileOperationPhase.executing);
      expect(await source.readAsString(), 'same');
      expect(await target.readAsString(), 'collision');
      expect(await journal.interrupted(), ['move']);
    },
  );
  test(
    'startup completes only recorded database commits without touching files',
    () async {
      final root = await Directory.systemTemp.createTemp('ahangban-commit-');
      addTearDown(() => root.delete(recursive: true));
      final disk = File(p.join(root.path, 'library.sqlite'));
      final media = File(p.join(root.path, 'media.wav'));
      await media.writeAsString('preserve');
      final original = AppDatabase.forTesting(NativeDatabase(disk));
      final journal = FileOperationJournal(original);
      for (final id in ['committed', 'interrupted']) {
        await journal.prepare(id, {'beforePath': media.path});
        await journal.advance(id, FileOperationPhase.executing);
        await journal.advance(id, FileOperationPhase.fileCommitted);
      }
      await journal.advance('committed', FileOperationPhase.databaseCommitted);
      await original.close();

      final reopened = AppDatabase.forTesting(NativeDatabase(disk));
      addTearDown(reopened.close);
      final recovery = FileOperationJournal(reopened);
      expect(await recovery.completeDatabaseCommitted(), 1);
      expect(await recovery.completeDatabaseCommitted(), 0);
      expect(await recovery.interrupted(), ['interrupted']);
      expect(
        (await recovery.inspect('committed')).phase,
        FileOperationPhase.completed,
      );
      expect(
        (await recovery.inspect('interrupted')).phase,
        FileOperationPhase.fileCommitted,
      );
      expect(await media.readAsString(), 'preserve');
    },
  );

  test(
    'forced child termination preserves committed journal for startup',
    timeout: const Timeout(Duration(minutes: 2)),
    () async {
      final root = await Directory.systemTemp.createTemp(
        'ahangban-child-crash-',
      );
      addTearDown(() => root.delete(recursive: true));
      final disk = File(p.join(root.path, 'library.sqlite'));
      final media = File(p.join(root.path, 'media.wav'))
        ..writeAsStringSync('preserve');
      final marker = File(p.join(root.path, 'database-committed.marker'));
      final dartName = Platform.isWindows ? 'dart.exe' : 'dart';
      final dartSdk = Platform.environment['DART_SDK'];
      final flutterRoot = Platform.environment['FLUTTER_ROOT'];
      final dartExecutable = dartSdk != null
          ? p.join(dartSdk, 'bin', dartName)
          : flutterRoot != null
          ? p.join(flutterRoot, 'bin', 'cache', 'dart-sdk', 'bin', dartName)
          : p.join(
              p.dirname(Platform.resolvedExecutable),
              '..',
              '..',
              '..',
              '..',
              '..',
              'bin',
              'cache',
              'dart-sdk',
              'bin',
              dartName,
            );
      final child = await Process.start(
        dartExecutable,
        ['tool/journal_crash_child.dart', disk.path, media.path, marker.path],
        workingDirectory: Directory.current.path,
        runInShell: false,
      );
      var childTerminated = false;
      addTearDown(() async {
        if (!childTerminated) {
          child.kill(ProcessSignal.sigkill);
        }
        await child.exitCode;
      });
      final childStdout = StringBuffer();
      final childStderr = StringBuffer();
      child.stdout.transform(systemEncoding.decoder).listen(childStdout.write);
      child.stderr.transform(systemEncoding.decoder).listen(childStderr.write);
      final markerDeadline = DateTime.now().add(const Duration(seconds: 30));
      while (!await marker.exists()) {
        if (DateTime.now().isAfter(markerDeadline)) {
          child.kill(ProcessSignal.sigkill);
          fail(
            'child did not publish databaseCommitted marker '
            '(stdout=$childStdout stderr=$childStderr)',
          );
        }
        await Future<void>.delayed(const Duration(milliseconds: 50));
      }
      expect(await marker.readAsString(), 'databaseCommitted\n');

      // SIGKILL/TerminateProcess is intentionally used: this is an abrupt
      // process death, not a simulated power loss or a graceful close.
      expect(child.kill(ProcessSignal.sigkill), isTrue);
      childTerminated = true;
      final exitCode = await child.exitCode;
      expect(exitCode, isNot(0));

      final reopened = AppDatabase.forTesting(NativeDatabase(disk));
      addTearDown(reopened.close);
      final recovery = FileOperationJournal(reopened);
      expect(await recovery.completeDatabaseCommitted(), 1);
      expect(
        (await recovery.inspect('child-crash')).phase,
        FileOperationPhase.completed,
      );
      expect(await recovery.interrupted(), ['child-earlier']);
      expect(
        (await recovery.inspect('child-earlier')).phase,
        FileOperationPhase.executing,
      );
      expect(await media.readAsString(), 'preserve');
    },
  );

  test('journal survives restart and rejects duplicate intent', () async {
    final root = await Directory.systemTemp.createTemp(
      'ahangban-journal-test-',
    );
    addTearDown(() => root.delete(recursive: true));
    final disk = File(p.join(root.path, 'library.sqlite'));

    final original = AppDatabase.forTesting(NativeDatabase(disk));
    final originalJournal = FileOperationJournal(original);
    await originalJournal.prepare('id', {
      'beforePath': 'الف.wav',
      'afterPath': 'ب.wav',
    });
    await originalJournal.advance('id', FileOperationPhase.executing);
    await original.close();

    final reopened = AppDatabase.forTesting(NativeDatabase(disk));
    addTearDown(reopened.close);
    final journal = FileOperationJournal(reopened);
    expect(await journal.interrupted(), ['id']);
    await expectLater(journal.prepare('id', {}), throwsA(isA<Exception>()));
    await expectLater(
      journal.advance('id', FileOperationPhase.completed),
      throwsStateError,
    );
    await journal.advance('id', FileOperationPhase.fileCommitted);
    await journal.advance('id', FileOperationPhase.databaseCommitted);
    await journal.advance('id', FileOperationPhase.completed);
    expect(await journal.interrupted(), isEmpty);
  });
}
