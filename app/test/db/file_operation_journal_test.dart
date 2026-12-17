import 'dart:io';

import 'package:app/data/job_queue/file_operation_journal.dart';
import 'package:app/db/app_database.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

void main() {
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
