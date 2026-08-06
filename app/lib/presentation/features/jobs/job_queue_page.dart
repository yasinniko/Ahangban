import 'package:app/domain/entities/job.dart';
import 'package:app/presentation/providers/app_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class JobQueuePage extends ConsumerWidget {
  const JobQueuePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final jobsAsync = ref.watch(jobsStreamProvider);

    return jobsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => Center(
        child: Text('Failed to load jobs: $error'),
      ),
      data: (jobs) {
        if (jobs.isEmpty) {
          return const Center(
            child: Text('No jobs yet. Scan a library to enqueue work.'),
          );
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

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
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
                  title: status.name.toUpperCase(),
                  count: grouped[status]!.length,
                ),
                ...grouped[status]!.map(
                  (job) => _JobTile(
                    job: job,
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
  }
}

class _JobSectionHeader extends StatelessWidget {
  const _JobSectionHeader({
    required this.title,
    required this.count,
  });

  final String title;
  final int count;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, top: 4),
      child: Text(
        '$title ($count)',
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
  });

  final Job job;
  final VoidCallback? onPause;
  final VoidCallback? onResume;
  final VoidCallback? onCancel;

  @override
  Widget build(BuildContext context) {
    final subtitle = StringBuffer(job.type.name);
    if (job.payload['filePath'] case final path?) {
      subtitle.write(' • $path');
    }
    if (job.errorMessage case final err?) {
      subtitle.write('\n$err');
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        isThreeLine: job.errorMessage != null,
        title: Text('${job.id.substring(0, 8)}…'),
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
            if (onPause != null)
              IconButton(
                tooltip: 'Pause',
                onPressed: onPause,
                icon: const Icon(Icons.pause_circle_outline),
              ),
            if (onResume != null)
              IconButton(
                tooltip: 'Resume',
                onPressed: onResume,
                icon: const Icon(Icons.play_circle_outline),
              ),
            if (onCancel != null)
              IconButton(
                tooltip: 'Cancel',
                onPressed: onCancel,
                icon: const Icon(Icons.cancel_outlined),
              ),
          ],
        ),
      ),
    );
  }
}
