import 'package:app/domain/entities/corrupted_file_log.dart';
import 'package:app/presentation/providers/integrity_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

/// Virtualized corrupted-files center.
class CorruptedFilesPage extends ConsumerWidget {
  const CorruptedFilesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(integrityUiProvider);
    final items = state.corrupted;

    if (state.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (items.isEmpty) {
      return const Center(
        child: Text('No corrupted files logged.', textAlign: TextAlign.center),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final log = items[index];
        return _CorruptedTile(
          key: ValueKey(log.id),
          log: log,
          onDelete: () => _confirmDelete(context, ref, log),
          onIgnore: () =>
              ref.read(integrityUiProvider.notifier).ignoreCorrupted(log),
          onRepair: () =>
              ref.read(integrityUiProvider.notifier).attemptRepair(log),
        );
      },
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    CorruptedFileLog log,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Quarantine / Delete'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'The following corrupted file will be moved to quarantine (.musesync-trash):\n',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              Text(
                '• ${p.basename(log.filePath)}',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              Text(log.filePath, style: const TextStyle(fontSize: 12)),
              const SizedBox(height: 12),
              Text(
                'Reasons: ${log.reasons.join(", ")}',
                style: const TextStyle(fontSize: 12, color: Colors.red),
              ),
              const SizedBox(height: 12),
              const Text(
                'Note: This action is reversible via the Job Queue (Undo).',
                style: TextStyle(fontStyle: FontStyle.italic, fontSize: 12),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            key: const Key('confirmDeleteCorruptedButton'),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Quarantine'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      ref.read(integrityUiProvider.notifier).deleteCorrupted(log);
    }
  }
}

class _CorruptedTile extends StatelessWidget {
  const _CorruptedTile({
    super.key,
    required this.log,
    required this.onDelete,
    required this.onIgnore,
    required this.onRepair,
  });

  final CorruptedFileLog log;
  final VoidCallback onDelete;
  final VoidCallback onIgnore;
  final VoidCallback onRepair;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final detectedAtStr = log.detectedAt.toLocal().toString().split('.').first;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      color: theme.colorScheme.errorContainer.withValues(alpha: 0.35),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    p.basename(log.filePath),
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Text(
                  detectedAtStr,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(log.filePath, style: theme.textTheme.bodySmall),
            const SizedBox(height: 8),
            Text('Corruption Reasons', style: theme.textTheme.labelLarge),
            const SizedBox(height: 4),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: [
                for (final reason in log.reasons)
                  Chip(
                    label: Text(reason),
                    visualDensity: VisualDensity.compact,
                    backgroundColor: theme.colorScheme.errorContainer,
                  ),
              ],
            ),
            if (log.inspectionJson != null) ...[
              const SizedBox(height: 8),
              Text(
                log.inspectionJson!,
                style: theme.textTheme.bodySmall?.copyWith(
                  fontFamily: 'monospace',
                ),
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
              ),
            ],
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                FilledButton.tonalIcon(
                  key: ValueKey('deleteCorrupted_${log.id}'),
                  onPressed: onDelete,
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Delete'),
                ),
                OutlinedButton.icon(
                  key: ValueKey('ignoreCorrupted_${log.id}'),
                  onPressed: onIgnore,
                  icon: const Icon(Icons.visibility_off_outlined),
                  label: const Text('Ignore'),
                ),
                TextButton.icon(
                  onPressed: onRepair,
                  icon: const Icon(Icons.build_outlined),
                  label: const Text('Attempt Repair'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
