import 'package:app/domain/dtos/preview_result.dart';
import 'package:app/domain/dtos/tag_write_request.dart';
import 'package:app/presentation/providers/organization_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:path/path.dart' as p;

/// Virtualized dry-run review. Widgets only render [PreviewResult] diffs.
class SmartPreviewPage extends ConsumerWidget {
  const SmartPreviewPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final org = ref.watch(organizationUiProvider);
    final preview = org.preview;
    final theme = Theme.of(context);

    if (preview == null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('No dry-run preview yet.'),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () => context.goNamed('organize'),
              child: const Text('Back to template'),
            ),
          ],
        ),
      );
    }

    final changes = preview.changes;
    final applying = org.phase == OrganizationReviewPhase.applying;
    final completed = org.phase == OrganizationReviewPhase.completed;

    return Column(
      children: [
        Material(
          color: _bannerColor(theme, org.phase),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Row(
              children: [
                Icon(_bannerIcon(org.phase)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _bannerTitle(org.phase),
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        preview.isDryRun
                            ? '${org.changeCount} proposed change(s) — nothing written yet'
                            : 'Applied ${org.lastApplyResult?.appliedCount ?? 0} change(s)',
                      ),
                    ],
                  ),
                ),
                if (completed)
                  TextButton(
                    onPressed: () {
                      ref.read(organizationUiProvider.notifier).resetToEditing();
                      context.goNamed('organize');
                    },
                    child: const Text('New plan'),
                  )
                else
                  TextButton(
                    onPressed: applying
                        ? null
                        : () => context.goNamed('organize'),
                    child: const Text('Edit'),
                  ),
              ],
            ),
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: changes.length,
            itemBuilder: (context, index) {
              return _ChangeDiffTile(change: changes[index]);
            },
          ),
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: applying
                        ? null
                        : () => context.goNamed('organize'),
                    child: const Text('Cancel'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: org.phase ==
                            OrganizationReviewPhase.pendingReview
                        ? () async {
                            final ok = await ref
                                .read(organizationUiProvider.notifier)
                                .applyPreview();
                            if (ok && context.mounted) {
                              // Stay on preview in Completed state.
                            }
                          }
                        : null,
                    icon: applying
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.check_circle_outline),
                    label: Text(
                      applying
                          ? 'Applying…'
                          : completed
                              ? 'Completed'
                              : 'Apply changes',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Color _bannerColor(ThemeData theme, OrganizationReviewPhase phase) {
    return switch (phase) {
      OrganizationReviewPhase.pendingReview =>
        theme.colorScheme.tertiaryContainer,
      OrganizationReviewPhase.applying => theme.colorScheme.secondaryContainer,
      OrganizationReviewPhase.completed => theme.colorScheme.primaryContainer,
      OrganizationReviewPhase.editing => theme.colorScheme.surfaceContainerHighest,
    };
  }

  IconData _bannerIcon(OrganizationReviewPhase phase) {
    return switch (phase) {
      OrganizationReviewPhase.pendingReview => Icons.rate_review_outlined,
      OrganizationReviewPhase.applying => Icons.hourglass_top,
      OrganizationReviewPhase.completed => Icons.task_alt,
      OrganizationReviewPhase.editing => Icons.edit_note,
    };
  }

  String _bannerTitle(OrganizationReviewPhase phase) {
    return switch (phase) {
      OrganizationReviewPhase.pendingReview => 'Pending Review',
      OrganizationReviewPhase.applying => 'Applying…',
      OrganizationReviewPhase.completed => 'Completed',
      OrganizationReviewPhase.editing => 'Editing',
    };
  }
}

class _ChangeDiffTile extends StatelessWidget {
  const _ChangeDiffTile({required this.change});

  final FileChangePreview change;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pathChanged = change.pathChanged;
    final tags = change.tagChanges;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              change.songId.length > 8
                  ? '${change.songId.substring(0, 8)}…'
                  : change.songId,
              style: theme.textTheme.labelLarge,
            ),
            const SizedBox(height: 8),
            if (pathChanged) ...[
              _DiffLine(
                label: 'From',
                value: change.currentPath,
                emphasis: false,
              ),
              _DiffLine(
                label: 'To',
                value: change.proposedPath,
                emphasis: true,
              ),
              Text(
                '${p.basename(change.currentPath)} → ${p.basename(change.proposedPath)}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ] else
              Text(
                change.currentPath,
                style: theme.textTheme.bodySmall,
              ),
            if (tags != null) ...[
              const SizedBox(height: 8),
              Text(
                'Tag changes',
                style: theme.textTheme.labelMedium,
              ),
              ..._tagDiffLines(tags),
            ],
            if (!change.willChange)
              Text(
                'No changes',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
          ],
        ),
      ),
    );
  }

  List<Widget> _tagDiffLines(TagWriteRequest tags) {
    final entries = <MapEntry<String, String?>>[
      MapEntry('title', tags.title),
      MapEntry('artist', tags.artistName),
      MapEntry('album', tags.albumTitle),
      MapEntry('year', tags.year?.toString()),
      MapEntry('track', tags.trackNumber?.toString()),
      MapEntry('genre', tags.genre),
    ];
    return [
      for (final entry in entries)
        if (entry.value != null)
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Text('${entry.key}: ${entry.value}'),
          ),
    ];
  }
}

class _DiffLine extends StatelessWidget {
  const _DiffLine({
    required this.label,
    required this.value,
    required this.emphasis,
  });

  final String label;
  final String value;
  final bool emphasis;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: RichText(
        text: TextSpan(
          style: theme.textTheme.bodySmall,
          children: [
            TextSpan(
              text: '$label: ',
              style: TextStyle(
                color: theme.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
            TextSpan(
              text: value,
              style: TextStyle(
                color: emphasis
                    ? theme.colorScheme.primary
                    : theme.colorScheme.onSurface,
                fontWeight: emphasis ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
