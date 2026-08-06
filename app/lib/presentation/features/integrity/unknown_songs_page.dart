import 'package:app/presentation/providers/integrity_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

/// Review + one-click Unknown/ moves with CSV/JSON export.
class UnknownSongsPage extends ConsumerStatefulWidget {
  const UnknownSongsPage({super.key});

  @override
  ConsumerState<UnknownSongsPage> createState() => _UnknownSongsPageState();
}

class _UnknownSongsPageState extends ConsumerState<UnknownSongsPage> {
  late final TextEditingController _rootController;

  @override
  void initState() {
    super.initState();
    _rootController = TextEditingController(
      text: ref.read(integrityUiProvider).libraryRoot,
    );
  }

  @override
  void dispose() {
    _rootController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(integrityUiProvider);
    final preview = state.unknownPreview;
    final theme = Theme.of(context);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _rootController,
                decoration: const InputDecoration(
                  labelText: 'Library root (Unknown/ destination)',
                  border: OutlineInputBorder(),
                  hintText: r'H:\Music',
                ),
                onChanged: (value) =>
                    ref.read(integrityUiProvider.notifier).setLibraryRoot(value),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  FilledButton.icon(
                    onPressed: () =>
                        ref.read(integrityUiProvider.notifier).previewUnknown(),
                    icon: const Icon(Icons.preview_outlined),
                    label: const Text('Preview Unknown'),
                  ),
                  FilledButton.tonalIcon(
                    onPressed: preview == null || preview.changes.isEmpty
                        ? null
                        : () => ref
                            .read(integrityUiProvider.notifier)
                            .applyUnknownMoves(),
                    icon: const Icon(Icons.drive_file_move_outline),
                    label: const Text('Move to Unknown/'),
                  ),
                  OutlinedButton.icon(
                    onPressed: preview == null || preview.changes.isEmpty
                        ? null
                        : () => ref
                            .read(integrityUiProvider.notifier)
                            .exportUnknownList(asJson: false),
                    icon: const Icon(Icons.table_rows_outlined),
                    label: const Text('Export CSV'),
                  ),
                  OutlinedButton.icon(
                    onPressed: preview == null || preview.changes.isEmpty
                        ? null
                        : () => ref
                            .read(integrityUiProvider.notifier)
                            .exportUnknownList(asJson: true),
                    icon: const Icon(Icons.data_object),
                    label: const Text('Export JSON'),
                  ),
                ],
              ),
              if (state.lastExportPath != null) ...[
                const SizedBox(height: 8),
                Text(
                  'Last export: ${state.lastExportPath}',
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ],
          ),
        ),
        Expanded(
          child: preview == null || preview.changes.isEmpty
              ? Center(
                  child: Text(
                    preview == null
                        ? 'Preview to list untagged / unidentified tracks.'
                        : 'No unknown tracks matched the current library.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
                  itemCount: preview.changes.length,
                  itemBuilder: (context, index) {
                    final change = preview.changes[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: const Icon(Icons.help_outline),
                        title: Text(p.basename(change.currentPath)),
                        subtitle: Text(
                          '${change.currentPath}\n→ ${change.proposedPath}',
                        ),
                        isThreeLine: true,
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
