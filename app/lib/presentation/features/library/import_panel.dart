import 'package:app/domain/entities/import_session.dart';
import 'package:app/presentation/providers/library_import_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ImportPanel extends ConsumerWidget {
  const ImportPanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sessions = ref.watch(importSessionsProvider);
    final picker = ref.watch(importPickerSupportedProvider);
    final busy = ref.watch(importActionsProvider);
    final actions = ref.read(importActionsProvider.notifier);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: Wrap(
            spacing: 12,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              FilledButton.icon(
                icon: const Icon(Icons.create_new_folder_outlined),
                label: const Text('Choose folder and import'),
                onPressed: picker && !busy ? actions.chooseAndStart : null,
              ),
              if (!picker)
                const Text(
                  'Directory import requires a desktop filesystem. Mobile folder access is not supported yet.',
                ),
              if (busy) const CircularProgressIndicator(),
            ],
          ),
        ),
        sessions.when(
          loading: () => const LinearProgressIndicator(),
          error: (_, _) => const Padding(
            padding: EdgeInsets.all(12),
            child: Text('Unable to load import sessions.'),
          ),
          data: (list) => Column(
            children: [
              for (final session in list)
                _SessionTile(key: ValueKey(session.id), session: session),
            ],
          ),
        ),
      ],
    );
  }
}

class _SessionTile extends ConsumerWidget {
  const _SessionTile({super.key, required this.session});
  final ImportSession session;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final actions = ref.read(importActionsProvider.notifier);
    final s = session;
    final jobs = ref.watch(importActiveJobsProvider(s.id));
    final errors = ref.watch(importFailedJobsProvider(s.id));
    final issues = ref.watch(importScanIssuesProvider(s.id));
    return Card(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      child: ExpansionTile(
        initiallyExpanded: s.active || s.state == ImportState.paused,
        title: Text(s.rootPath, maxLines: 2, overflow: TextOverflow.ellipsis),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${s.state.name} • ${s.finished}/${s.queued} jobs finished'),
            LinearProgressIndicator(
              value: s.state == ImportState.scanning
                  ? null
                  : s.queued == 0
                  ? (s.scanComplete ? 1 : 0)
                  : (s.finished / s.queued).clamp(0.0, 1.0),
            ),
          ],
        ),
        childrenPadding: const EdgeInsets.all(12),
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 8,
            children: [
              Text('Files: ${s.total}'),
              Text('Audio: ${s.discovered}'),
              Text('Queued: ${s.queued}'),
              Text('Processed: ${s.processed}'),
              Text('Skipped: ${s.skipped}'),
              Text('Failed: ${s.failed}'),
              Text('Cancelled: ${s.cancelled}'),
              Text('Folder errors: ${s.scanErrors}'),
            ],
          ),
          if (s.errorMessage != null) Text(s.errorMessage!),
          Wrap(
            spacing: 8,
            children: [
              if (s.active)
                OutlinedButton.icon(
                  icon: const Icon(Icons.pause),
                  label: const Text('Pause'),
                  onPressed: () => actions.pause(s.id),
                ),
              if (s.canResume)
                FilledButton.tonalIcon(
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('Resume'),
                  onPressed: () => actions.resume(s.id),
                ),
              if (s.canCancel)
                OutlinedButton.icon(
                  icon: const Icon(Icons.cancel_outlined),
                  label: const Text('Cancel'),
                  onPressed: () => actions.cancel(s.id),
                ),
            ],
          ),
          jobs.when(
            loading: () => const LinearProgressIndicator(),
            error: (_, _) => const Text('Unable to read active jobs'),
            data: (list) => Column(
              children: [
                if (list.isNotEmpty) const Text('Active jobs (up to 20)'),
                for (final job in list)
                  ListTile(
                    dense: true,
                    title: Text(
                      job.payload['filePath'] ?? job.id,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Text(job.status.name),
                  ),
              ],
            ),
          ),
          errors.when(
            data: (list) => Column(
              children: [
                if (list.isNotEmpty)
                  const Text('Recent failed jobs (up to 20)'),
                for (final job in list)
                  ListTile(
                    dense: true,
                    title: Text(job.payload['filePath'] ?? job.id),
                    subtitle: Text(job.errorMessage ?? 'Import job failed'),
                  ),
              ],
            ),
            error: (_, _) => const Text('Unable to read failed jobs'),
            loading: () => const SizedBox(),
          ),
          issues.when(
            data: (list) =>
                Column(children: [for (final issue in list) Text(issue)]),
            error: (_, _) => const Text('Unable to read scan warnings'),
            loading: () => const SizedBox(),
          ),
        ],
      ),
    );
  }
}
