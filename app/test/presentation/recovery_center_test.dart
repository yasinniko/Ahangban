import 'dart:io';

import 'package:app/data/job_queue/file_operation_journal.dart';
import 'package:app/db/app_database.dart';
import 'package:app/presentation/features/jobs/recovery_center_page.dart';
import 'package:app/presentation/localization/app_localizations.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _ReviewJournal implements FileOperationJournal {
  int inspections = 0;
  bool resolved = false;

  @override
  Future<List<InterruptedFileOperation>> interruptedOperations() async =>
      resolved ? const <InterruptedFileOperation>[] : const [
        InterruptedFileOperation('operation-1', FileOperationPhase.executing),
      ];

  @override
  Future<FileOperationInspection> inspect(String id) async {
    inspections++;
    return FileOperationInspection(
      id,
      FileOperationPhase.executing,
      const {},
      const [
        FileOperationObservation(
          'sample.mp3',
          FileSystemEntityType.file,
          sha256Hex: 'abc',
        ),
      ],
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  testWidgets('reviews phase and inspects only on request', (tester) async {
    final journal = _ReviewJournal();
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [AppLocalizationsDelegate()],
        home: RecoveryCenterPage(journal: journal),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('executing'), findsOneWidget);
    expect(journal.inspections, 0);
    await tester.tap(find.text('Inspect operation'));
    await tester.pumpAndSettle();
    expect(find.textContaining('SHA-256'), findsOneWidget);
    expect(journal.inspections, 1);
  });

  testWidgets('refresh clears resolved work without inspecting files', (tester) async {
    final journal = _ReviewJournal();
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [AppLocalizationsDelegate()],
        home: RecoveryCenterPage(journal: journal),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('executing'), findsOneWidget);
    journal.resolved = true;
    await tester.tap(find.byIcon(Icons.refresh));
    await tester.pumpAndSettle();
    expect(find.textContaining('executing'), findsNothing);
    expect(find.text('Inspect operation'), findsNothing);
    expect(journal.inspections, 0);
    expect(tester.takeException(), isNull);
  });

  test('lists persisted interrupted phases without changing them', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    final journal = FileOperationJournal(db);
    await journal.prepare('operation-1', {'sourcePath': 'sample.mp3'});
    await journal.advance('operation-1', FileOperationPhase.executing);
    expect(
      (await journal.interruptedOperations()).single.phase,
      FileOperationPhase.executing,
    );
    expect((await journal.interruptedOperations()).single.id, 'operation-1');
    await db.close();
  });
}
