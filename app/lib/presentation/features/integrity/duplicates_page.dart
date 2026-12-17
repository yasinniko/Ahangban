import 'package:app/domain/entities/duplicate_group.dart';
import 'package:app/presentation/providers/integrity_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

String _evidenceLabel(DuplicateMatchStrategy strategy) => switch (strategy) {
  DuplicateMatchStrategy.audioHash => 'Audio payload hash',
  DuplicateMatchStrategy.fingerprint => 'Acoustic fingerprint',
  DuplicateMatchStrategy.durationBitrate => 'Duration and bitrate',
  DuplicateMatchStrategy.metadata => 'Matching metadata',
};

/// Virtualized duplicate resolution — one ListView.builder row per group.
///
/// Collapsed rows stay cheap (~fixed height). Only the expanded group mounts
/// the side-by-side member diffs, so 5,000 groups stay scrollable.
class DuplicatesPage extends ConsumerWidget {
  const DuplicatesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(integrityUiProvider);
    final groups = state.groups;
    final theme = Theme.of(context);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Recommended keep is highlighted. Override per group or auto-resolve all.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                onPressed: state.isLoading || state.isResolving
                    ? null
                    : () => ref
                          .read(integrityUiProvider.notifier)
                          .runDuplicateDetection(),
                icon: const Icon(Icons.find_replace),
                label: const Text('Scan'),
              ),
              const SizedBox(width: 8),
              FilledButton.icon(
                key: const Key('autoResolveAllButton'),
                onPressed: state.isResolving || groups.isEmpty
                    ? null
                    : () => _confirmAutoResolveAll(context, ref, groups),
                icon: state.isResolving
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.auto_fix_high),
                label: const Text('Auto-Resolve All'),
              ),
            ],
          ),
        ),
        Expanded(
          child: groups.isEmpty
              ? Center(
                  child: Text(
                    state.isLoading
                        ? 'Loading duplicate groups…'
                        : 'No duplicate groups yet. Run Scan to detect.',
                    textAlign: TextAlign.center,
                  ),
                )
              : ListView.builder(
                  // Fixed extent only while fully collapsed (max scroll perf).
                  itemExtent: state.expandedGroupId == null ? 132 : null,
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
                  itemCount: groups.length,
                  itemBuilder: (context, index) {
                    final group = groups[index];
                    final expanded = state.expandedGroupId == group.group.id;
                    return _DuplicateGroupTile(
                      key: ValueKey(group.group.id),
                      view: group,
                      expanded: expanded,
                      onToggle: () => ref
                          .read(integrityUiProvider.notifier)
                          .toggleExpanded(group.group.id),
                      onKeep: (songId) => ref
                          .read(integrityUiProvider.notifier)
                          .overrideKeep(
                            groupId: group.group.id,
                            songId: songId,
                          ),
                      onResolve: () =>
                          _confirmResolveGroup(context, ref, group),
                      resolving: state.isResolving,
                    );
                  },
                ),
        ),
      ],
    );
  }

  Future<void> _confirmResolveGroup(
    BuildContext context,
    WidgetRef ref,
    DuplicateGroupView groupView,
  ) async {
    final keep =
        groupView.members.where((m) => m.isUserKeep).firstOrNull ??
        (groupView.members.isEmpty ? null : groupView.members.first);
    final filesToQuarantine = groupView.members
        .where((m) => m.songId != keep?.songId)
        .map((m) => m.filePath)
        .toList();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Quarantine'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'The following ${filesToQuarantine.length} file(s) will be moved to quarantine (.musesync-trash):\n',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              for (final f in filesToQuarantine)
                Text(
                  '• ${p.basename(f)} ($f)',
                  style: const TextStyle(fontSize: 12),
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
            key: const Key('confirmQuarantineButton'),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Quarantine'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      ref.read(integrityUiProvider.notifier).resolveGroup(groupView.group.id);
    }
  }

  Future<void> _confirmAutoResolveAll(
    BuildContext context,
    WidgetRef ref,
    List<DuplicateGroupView> groups,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Auto-Resolve All'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'This will quarantine files in groups with matching audio payload hashes. Other groups will be skipped.\n',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const Text(
              'Note: This action is reversible via the Job Queue (Undo).',
              style: TextStyle(fontStyle: FontStyle.italic, fontSize: 12),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            key: const Key('confirmAutoResolveButton'),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Auto-Resolve All'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      ref.read(integrityUiProvider.notifier).autoResolveAll();
    }
  }
}

class _DuplicateGroupTile extends StatelessWidget {
  const _DuplicateGroupTile({
    super.key,
    required this.view,
    required this.expanded,
    required this.onToggle,
    required this.onKeep,
    required this.onResolve,
    required this.resolving,
  });

  final DuplicateGroupView view;
  final bool expanded;
  final VoidCallback onToggle;
  final ValueChanged<String> onKeep;
  final VoidCallback onResolve;
  final bool resolving;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLowConfidence =
        view.group.matchStrategy == DuplicateMatchStrategy.durationBitrate;
    final keep =
        view.members.where((m) => m.isUserKeep).firstOrNull ??
        (view.members.isEmpty ? null : view.members.first);

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Column(
        children: [
          ListTile(
            onTap: onToggle,
            leading: Icon(expanded ? Icons.expand_less : Icons.expand_more),
            title: Text(
              '${_evidenceLabel(view.group.matchStrategy)} • ${view.members.length} files',
            ),
            subtitle: Text(
              isLowConfidence
                  ? 'Similar files (duration/bitrate match only)'
                  : (keep == null
                        ? 'No keep candidate'
                        : 'Keep: ${keep.title} (${p.basename(keep.filePath)})'),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            trailing: isLowConfidence
                ? Tooltip(
                    message:
                        'Low-confidence match (duration/bitrate only). Automatic resolution disabled.',
                    child: Chip(
                      avatar: Icon(
                        Icons.warning_amber_rounded,
                        size: 16,
                        color: theme.colorScheme.onErrorContainer,
                      ),
                      label: const Text('Similar, low confidence'),
                      backgroundColor: theme.colorScheme.errorContainer,
                    ),
                  )
                : FilledButton.tonal(
                    onPressed: resolving ? null : onResolve,
                    child: const Text('Resolve'),
                  ),
          ),
          if (expanded)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              child: Column(
                children: [
                  for (final member in view.members)
                    _MemberDiffCard(
                      member: member,
                      isLowConfidence: isLowConfidence,
                      onSelectKeep: () => onKeep(member.songId),
                    ),
                ],
              ),
            ),
          if (!expanded && keep != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  if (keep.isLossless)
                    Chip(
                      label: const Text('Lossless'),
                      visualDensity: VisualDensity.compact,
                      backgroundColor: theme.colorScheme.primaryContainer,
                    )
                  else
                    Chip(
                      label: Text(keep.format?.toUpperCase() ?? 'LOSSY'),
                      visualDensity: VisualDensity.compact,
                    ),
                  if (keep.bitrateKbps != null)
                    Chip(
                      label: Text('${keep.bitrateKbps} kbps'),
                      visualDensity: VisualDensity.compact,
                    ),
                  Chip(
                    label: Text('meta ${keep.metadataScore}/6'),
                    visualDensity: VisualDensity.compact,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _MemberDiffCard extends StatelessWidget {
  const _MemberDiffCard({
    required this.member,
    required this.isLowConfidence,
    required this.onSelectKeep,
  });

  final DuplicateMemberView member;
  final bool isLowConfidence;
  final VoidCallback onSelectKeep;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final selected = member.isUserKeep;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: selected && !isLowConfidence
              ? theme.colorScheme.primary
              : theme.colorScheme.outlineVariant,
          width: selected && !isLowConfidence ? 2 : 1,
        ),
        color: selected && !isLowConfidence
            ? theme.colorScheme.primaryContainer.withValues(alpha: 0.35)
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  member.title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (member.isRecommended && !isLowConfidence)
                const Padding(
                  padding: EdgeInsets.only(right: 8),
                  child: Chip(
                    label: Text('Recommended'),
                    visualDensity: VisualDensity.compact,
                    avatar: Icon(Icons.star, size: 16),
                  ),
                ),
              if (!isLowConfidence)
                TextButton(
                  onPressed: selected ? null : onSelectKeep,
                  child: Text(selected ? 'Keeping' : 'Keep this'),
                ),
            ],
          ),
          Text(
            member.filePath,
            style: theme.textTheme.bodySmall,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              _Badge(
                label: member.isLossless
                    ? 'Lossless'
                    : (member.format?.toUpperCase() ?? 'Lossy'),
                emphasize: member.isLossless,
              ),
              _Badge(
                label: member.bitrateKbps == null
                    ? 'Bitrate n/a'
                    : '${member.bitrateKbps} kbps',
              ),
              _Badge(label: 'Score ${member.qualityScore.toStringAsFixed(0)}'),
              _Badge(label: 'Metadata ${member.metadataScore}/6'),
              if (member.durationMs != null)
                _Badge(
                  label: '${(member.durationMs! / 1000).toStringAsFixed(0)}s',
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.label, this.emphasize = false});

  final String label;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Chip(
      label: Text(label),
      visualDensity: VisualDensity.compact,
      backgroundColor: emphasize ? theme.colorScheme.tertiaryContainer : null,
    );
  }
}
