import 'package:app/domain/entities/dashboard_stats.dart';
import 'package:app/presentation/providers/dashboard_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:app/presentation/localization/app_localizations.dart';

/// High-level overview — stats come pre-aggregated from Drift SQL.
class HomeDashboardPage extends ConsumerWidget {
  const HomeDashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncStats = ref.watch(dashboardStatsProvider);
    final theme = Theme.of(context);
    final l10n = context.l10n;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(l10n.dashboard, style: theme.textTheme.headlineSmall),
        const SizedBox(height: 4),
        Text(
          l10n.dashboardDescription,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 20),
        asyncStats.when(
          loading: () => const Center(
            child: Padding(
              padding: EdgeInsets.all(32),
              child: CircularProgressIndicator(),
            ),
          ),
          error: (error, _) => Text(
            l10n.failedToLoadStats(error),
            style: TextStyle(color: theme.colorScheme.error),
          ),
          data: (stats) => _StatsGrid(stats: stats),
        ),
        const SizedBox(height: 24),
        Text(l10n.quickLinks, style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ActionChip(
              avatar: const Icon(Icons.settings_outlined, size: 18),
              label: Text(l10n.settings),
              onPressed: () => context.push('/settings'),
            ),
            ActionChip(
              avatar: const Icon(Icons.history, size: 18),
              label: Text(l10n.history),
              onPressed: () => context.push('/history'),
            ),
            ActionChip(
              avatar: const Icon(Icons.health_and_safety_outlined, size: 18),
              label: Text(l10n.integrity),
              onPressed: () => context.go('/integrity'),
            ),
            ActionChip(
              avatar: const Icon(Icons.queue_music_outlined, size: 18),
              label: Text(l10n.jobs),
              onPressed: () => context.go('/jobs'),
            ),
          ],
        ),
      ],
    );
  }
}

class _StatsGrid extends StatelessWidget {
  const _StatsGrid({required this.stats});

  final DashboardStats stats;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tiles = [
      _StatTile(
        label: l10n.totalSongs,
        value: '${stats.totalSongs}',
        icon: Icons.library_music_outlined,
      ),
      _StatTile(
        label: l10n.missingTags,
        value: '${stats.missingTags}',
        icon: Icons.label_off_outlined,
      ),
      _StatTile(
        label: l10n.corruptedFiles,
        value: '${stats.corruptedFiles}',
        icon: Icons.broken_image_outlined,
      ),
      _StatTile(
        label: l10n.duplicateGroups,
        value: '${stats.duplicateGroups}',
        icon: Icons.content_copy_outlined,
      ),
      _StatTile(
        label: l10n.pendingJobs,
        value: '${stats.pendingJobs}',
        icon: Icons.hourglass_empty,
      ),
      _StatTile(
        label: l10n.activeJobs,
        value: '${stats.runningJobs}',
        icon: Icons.play_circle_outline,
        subtitle: l10n.jobsSummary(stats.completedJobs, stats.failedJobs),
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = constraints.maxWidth >= 720 ? 3 : 2;
        final width =
            (constraints.maxWidth - (crossAxisCount - 1) * 12) / crossAxisCount;
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            for (final tile in tiles) SizedBox(width: width, child: tile),
          ],
        );
      },
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.label,
    required this.value,
    required this.icon,
    this.subtitle,
  });

  final String label;
  final String value;
  final IconData icon;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 22, color: theme.colorScheme.primary),
            const SizedBox(height: 12),
            Text(value, style: theme.textTheme.headlineSmall),
            Text(label, style: theme.textTheme.labelLarge),
            if (subtitle != null)
              Text(
                subtitle!,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
