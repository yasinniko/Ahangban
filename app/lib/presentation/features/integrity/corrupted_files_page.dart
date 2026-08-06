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

    if (items.isEmpty) {
      return Center(
        child: Text(
          state.isLoading
              ? 'Loading corruption logs…'
              : 'No corrupted files logged.',
          textAlign: TextAlign.center,
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final log = items[index];
        return _CorruptedTile(
          log: log,
          onDelete: () =>
              ref.read(integrityUiProvider.notifier).deleteCorrupted(log),
          onIgnore: () =>
              ref.read(integrityUiProvider.notifier).ignoreCorrupted(log),
          onRepair: () =>
              ref.read(integrityUiProvider.notifier).attemptRepair(log),
        );
      },
    );
  }
}

class _CorruptedTile extends StatelessWidget {
  const _CorruptedTile({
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
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      color: theme.colorScheme.errorContainer.withValues(alpha: 0.35),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              p.basename(log.filePath),
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(log.filePath, style: theme.textTheme.bodySmall),
            const SizedBox(height: 8),
            Text(
              'Corruption',
              style: theme.textTheme.labelLarge,
            ),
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
                  onPressed: onDelete,
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Delete'),
                ),
                OutlinedButton.icon(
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
