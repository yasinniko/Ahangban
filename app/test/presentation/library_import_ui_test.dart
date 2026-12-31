import 'package:app/domain/entities/import_session.dart';
import 'package:app/domain/entities/job.dart';
import 'package:app/presentation/features/library/import_panel.dart';
import 'package:app/presentation/providers/library_import_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _Actions extends ImportActions {
  final calls = <String>[];
  @override
  Future<void> chooseAndStart() async => calls.add('choose');
  @override
  Future<void> pause(String id) async => calls.add('pause:$id');
  @override
  Future<void> resume(String id) async => calls.add('resume:$id');
  @override
  Future<void> cancel(String id) async => calls.add('cancel:$id');
}

ImportSession _session(ImportState state) => ImportSession(
  id: 'synthetic',
  rootPath: '/synthetic/music',
  state: state,
  scanComplete: true,
  total: 3,
  discovered: 3,
  queued: 3,
  processed: 1,
  skipped: 0,
  failed: 1,
  cancelled: 0,
  scanErrors: 0,
);

void main() {
  for (final status in [ImportState.processing, ImportState.paused]) {
    testWidgets('import panel shows progress and controls for ${status.name}', (
      tester,
    ) async {
      final actions = _Actions();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            importActionsProvider.overrideWith(() => actions),
            importPickerSupportedProvider.overrideWithValue(true),
            importSessionsProvider.overrideWith(
              (ref) => Stream.value([_session(status)]),
            ),
            importActiveJobsProvider('synthetic').overrideWith(
              (ref) => Stream.value(<Job>[
                Job(
                  id: 'active',
                  type: JobType.audioParse,
                  status: JobStatus.pending,
                  createdAt: DateTime.utc(2026),
                  payload: {'filePath': '/synthetic/file.wav'},
                ),
              ]),
            ),
            importFailedJobsProvider(
              'synthetic',
            ).overrideWith((ref) => Stream.value(<Job>[])),
            importScanIssuesProvider(
              'synthetic',
            ).overrideWith((ref) => Stream.value(<String>[])),
          ],
          child: const MaterialApp(
            home: Scaffold(body: SingleChildScrollView(child: ImportPanel())),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Files: 3'), findsOneWidget);
      expect(find.text('Processed: 1'), findsOneWidget);
      expect(find.text('Failed: 1'), findsOneWidget);
      expect(find.text('/synthetic/file.wav'), findsOneWidget);
      await tester.tap(find.text('Choose folder and import'));
      await tester.pump();
      final control = status == ImportState.paused ? 'Resume' : 'Pause';
      await tester.ensureVisible(find.text(control));
      await tester.tap(find.text(control));
      await tester.ensureVisible(find.text('Cancel'));
      await tester.tap(find.text('Cancel'));
      expect(actions.calls, [
        'choose',
        '${control.toLowerCase()}:synthetic',
        'cancel:synthetic',
      ]);
    });
  }
  testWidgets('unsupported platform cannot launch raw-path folder selector', (
    tester,
  ) async {
    final actions = _Actions();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          importActionsProvider.overrideWith(() => actions),
          importPickerSupportedProvider.overrideWithValue(false),
          importSessionsProvider.overrideWith(
            (ref) => Stream.value(<ImportSession>[]),
          ),
        ],
        child: const MaterialApp(home: Scaffold(body: ImportPanel())),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Mobile folder access is not supported'),
      findsOneWidget,
    );
    final button = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Choose folder and import'),
    );
    expect(button.onPressed, isNull);
    expect(actions.calls, isEmpty);
  });
}
