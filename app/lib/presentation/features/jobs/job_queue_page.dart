import 'package:app/data/job_queue/file_operation_journal.dart';
import 'package:app/db/app_database.dart';
import 'package:app/di/service_locator.dart';
import 'package:app/presentation/features/jobs/recovery_center_page.dart';
import 'package:app/domain/dtos/undo_payload.dart';
import 'package:app/domain/entities/job.dart';
import 'package:app/presentation/providers/app_providers.dart';
import 'package:app/presentation/providers/organization_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:app/presentation/localization/app_localizations.dart';

class JobQueuePage extends ConsumerWidget {
  const JobQueuePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final jobsAsync = ref.watch(jobsStreamProvider);
    final orgJobsAsync = ref.watch(organizationJobsProvider);
    final l10n = context.l10n;

    final queue = jobsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => Center(child: Text(l10n.failedToLoadStats(error))),
      data: (jobs) {
        if (jobs.isEmpty) {
          return Center(child: Text(l10n.noJobsYet));
        }

        final grouped = <JobStatus, List<Job>>{
          JobStatus.running: [],
          JobStatus.pending: [],
          JobStatus.paused: [],
          JobStatus.failed: [],
          JobStatus.completed: [],
          JobStatus.cancelled: [],
        };
        for (final job in jobs) {
          grouped[job.status]?.add(job);
        }

        final undoReady = orgJobsAsync.maybeWhen(
          data: (orgJobs) => orgJobs
              .where(
                (j) =>
                    j.type == JobType.undo &&
                    (j.status == JobStatus.paused ||
                        j.status == JobStatus.pending ||
                        j.status == JobStatus.failed),
              )
              .toList(growable: false),
          orElse: () => const <Job>[],
        );

        final orgHistory = orgJobsAsync.maybeWhen(
          data: (orgJobs) => orgJobs
              .where(
                (j) =>
                    j.status == JobStatus.completed &&
                    (j.type == JobType.undo ||
                        j.type == JobType.fileOrganize ||
                        j.type == JobType.tagWrite),
              )
              .toList(growable: false),
          orElse: () => const <Job>[],
        );

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (undoReady.isNotEmpty) ...[
              _JobSectionHeader(title: l10n.undoReady, count: null),
              ...undoReady.map(
                (job) => _JobTile(
                  job: job,
                  emphasizeUndo: true,
                  onUndo: () =>
                      ref.read(jobActionsProvider.notifier).runUndo(job),
                  onPause: job.canPause
                      ? () =>
                            ref.read(jobActionsProvider.notifier).pause(job.id)
                      : null,
                  onResume: job.canResume
                      ? () =>
                            ref.read(jobActionsProvider.notifier).resume(job.id)
                      : null,
                  onCancel: job.canCancel
                      ? () =>
                            ref.read(jobActionsProvider.notifier).cancel(job.id)
                      : null,
                ),
              ),
              const SizedBox(height: 16),
            ],
            if (orgHistory.isNotEmpty) ...[
              _JobSectionHeader(
                title: l10n.organizationHistory,
                count: orgHistory.length,
              ),
              ...orgHistory.map(
                (job) => _JobTile(
                  job: job,
                  onUndo: job.type == JobType.undo
                      ? () => ref.read(jobActionsProvider.notifier).runUndo(job)
                      : null,
                ),
              ),
              const SizedBox(height: 16),
            ],
            for (final status in [
              JobStatus.running,
              JobStatus.pending,
              JobStatus.paused,
              JobStatus.failed,
              JobStatus.completed,
              JobStatus.cancelled,
            ])
              if ((grouped[status] ?? const []).isNotEmpty) ...[
                _JobSectionHeader(
                  title: l10n.jobStatus(status.name),
                  count: grouped[status]!.length,
                ),
                ...grouped[status]!.map(
                  (job) => _JobTile(
                    job: job,
                    emphasizeUndo:
                        job.type == JobType.undo &&
                        (job.status == JobStatus.paused ||
                            job.status == JobStatus.pending),
                    onUndo:
                        job.type == JobType.undo &&
                            job.status != JobStatus.completed &&
                            job.status != JobStatus.cancelled
                        ? () =>
                              ref.read(jobActionsProvider.notifier).runUndo(job)
                        : null,
                    onPause: job.canPause
                        ? () => ref
                              .read(jobActionsProvider.notifier)
                              .pause(job.id)
                        : null,
                    onResume: job.canResume
                        ? () => ref
                              .read(jobActionsProvider.notifier)
                              .resume(job.id)
                        : null,
                    onCancel: job.canCancel
                        ? () => ref
                              .read(jobActionsProvider.notifier)
                              .cancel(job.id)
                        : null,
                  ),
                ),
                const SizedBox(height: 12),
              ],
          ],
        );
      },
    );
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: OutlinedButton.icon(
              icon: const Icon(Icons.manage_search),
              label: Text(l10n.recoveryCenter),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => RecoveryCenterPage(
                    journal: FileOperationJournal(getIt<AppDatabase>()),
                  ),
                ),
              ),
            ),
          ),
        ),
        Expanded(child: queue),
      ],
    );
  }
}

class _JobSectionHeader extends StatelessWidget {
  const _JobSectionHeader({required this.title, required this.count});

  final String title;
  final int? count;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final label = count == null ? title : '$title ($count)';
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, top: 4),
      child: Text(
        label,
        style: theme.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _JobTile extends StatelessWidget {
  const _JobTile({
    required this.job,
    this.onPause,
    this.onResume,
    this.onCancel,
    this.onUndo,
    this.emphasizeUndo = false,
  });

  final Job job;
  final VoidCallback? onPause;
  final VoidCallback? onResume;
  final VoidCallback? onCancel;
  final VoidCallback? onUndo;
  final bool emphasizeUndo;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final undo = UndoPayload.tryFromJobPayload(job.payload);
    final subtitle = StringBuffer(l10n.jobType(job.type.name));
    if (job.payload['filePath'] case final path?) {
      // Unicode directional isolates keep filesystem paths readable when
      // surrounded by Persian text, without changing the app's RTL layout.
      subtitle.write(' • \u2066$path\u2069');
    }
    if (undo != null) {
      subtitle.write(
        '\n${undo.operation.name}: \u2066${undo.beforePath}\u2069',
      );
      if (undo.beforePath != undo.afterPath) {
        subtitle.write(' → \u2066${undo.afterPath}\u2069');
      }
    }
    if (job.errorMessage case final err?) {
      subtitle.write('\n$err');
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      color: emphasizeUndo ? theme.colorScheme.tertiaryContainer : null,
      child: ListTile(
        isThreeLine: true,
        title: Text(
          '${job.id.substring(0, 8)}… • ${l10n.jobStatus(job.status.name)}',
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(subtitle.toString()),
            const SizedBox(height: 6),
            LinearProgressIndicator(value: job.progress.clamp(0.0, 1.0)),
          ],
        ),
        trailing: Wrap(
          spacing: 4,
          children: [
            if (onUndo != null)
              emphasizeUndo
                  ? FilledButton.tonalIcon(
                      onPressed: onUndo,
                      icon: const Icon(Icons.undo),
                      label: Text(l10n.undo),
                    )
                  : IconButton(
                      tooltip: l10n.undo,
                      onPressed: onUndo,
                      icon: const Icon(Icons.undo),
                    ),
            if (onPause != null)
              IconButton(
                tooltip: l10n.pause,
                onPressed: onPause,
                icon: const Icon(Icons.pause_circle_outline),
              ),
            if (onResume != null)
              IconButton(
                tooltip: l10n.resume,
                onPressed: onResume,
                icon: const Icon(Icons.play_circle_outline),
              ),
            if (onCancel != null)
              IconButton(
                tooltip: l10n.cancel,
                onPressed: onCancel,
                icon: const Icon(Icons.cancel_outlined),
              ),
          ],
        ),
      ),
    );
  }
}
