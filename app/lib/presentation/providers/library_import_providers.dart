import 'dart:io';

import 'package:app/application/library_import_coordinator.dart';
import 'package:app/data/imports/drift_import_repository.dart';
import 'package:app/di/service_locator.dart';
import 'package:app/domain/entities/import_session.dart';
import 'package:app/domain/entities/job.dart';
import 'package:app/presentation/core/ui_message.dart';
import 'package:file_selector/file_selector.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final importRepositoryProvider = Provider<DriftImportRepository>(
  (ref) => getIt<DriftImportRepository>(),
);
final importCoordinatorProvider = Provider<LibraryImportCoordinator>(
  (ref) => getIt<LibraryImportCoordinator>(),
);
final importSessionsProvider = StreamProvider<List<ImportSession>>(
  (ref) => ref.watch(importRepositoryProvider).watchSessions(),
);
final importActiveJobsProvider = StreamProvider.autoDispose
    .family<List<Job>, String>(
      (ref, id) => ref.watch(importRepositoryProvider).watchActiveJobs(id),
    );
final importFailedJobsProvider = StreamProvider.autoDispose
    .family<List<Job>, String>(
      (ref, id) => ref.watch(importRepositoryProvider).watchFailedJobs(id),
    );
final importScanIssuesProvider = StreamProvider.autoDispose
    .family<List<String>, String>(
      (ref, id) => ref.watch(importRepositoryProvider).watchScanIssues(id),
    );

typedef PickDirectory = Future<String?> Function();
final importPickerSupportedProvider = Provider<bool>(
  (ref) => Platform.isWindows || Platform.isLinux || Platform.isMacOS,
);
final importDirectoryPickerProvider = Provider<PickDirectory>(
  (ref) =>
      () => getDirectoryPath(),
);

final importActionsProvider = NotifierProvider<ImportActions, bool>(
  ImportActions.new,
);

class ImportActions extends Notifier<bool> {
  @override
  bool build() => false;

  Future<void> chooseAndStart() async {
    if (state || !ref.read(importPickerSupportedProvider)) return;
    state = true;
    try {
      final root = await ref.read(importDirectoryPickerProvider)();
      if (root != null && root.isNotEmpty) {
        await ref.read(importCoordinatorProvider).start(root);
      }
    } catch (_) {
      ref
          .read(uiMessageProvider.notifier)
          .show(
            'Unable to start the selected directory import.',
            isError: true,
          );
    } finally {
      state = false;
    }
  }

  Future<void> pause(String id) =>
      _control(() => ref.read(importCoordinatorProvider).pause(id));
  Future<void> resume(String id) =>
      _control(() => ref.read(importCoordinatorProvider).resume(id));
  Future<void> cancel(String id) =>
      _control(() => ref.read(importCoordinatorProvider).cancel(id));

  Future<void> _control(Future<void> Function() operation) async {
    try {
      await operation();
    } catch (_) {
      ref
          .read(uiMessageProvider.notifier)
          .show('Unable to change import state.', isError: true);
    }
  }
}
