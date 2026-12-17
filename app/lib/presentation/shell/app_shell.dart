import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/ui_message.dart';
import '../providers/settings_providers.dart';
import '../theme/app_theme.dart';
import '../localization/app_localizations.dart';

class AppShell extends ConsumerWidget {
  const AppShell({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    // Ensure settings (workers / theme / rate limits) hydrate at app start.
    ref.watch(settingsProvider);

    ref.listen(uiMessageProvider, (previous, next) {
      if (next == null) {
        return;
      }
      final messenger = ScaffoldMessenger.of(context);
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(next.text),
            backgroundColor: next.isError
                ? Theme.of(context).colorScheme.error
                : null,
          ),
        );
      ref.read(uiMessageProvider.notifier).clear();
    });

    final width = MediaQuery.sizeOf(context).width;
    final useRail = width >= 900;
    final useDrawer = width >= 600 && width < 900;

    if (useRail) {
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: navigationShell.currentIndex,
              onDestinationSelected: navigationShell.goBranch,
              labelType: NavigationRailLabelType.all,
              leading: const Padding(
                padding: EdgeInsets.only(top: 8, bottom: 16),
                child: Icon(Icons.library_music),
              ),
              trailing: Column(
                children: [
                  IconButton(
                    tooltip: l10n.settings,
                    onPressed: () => context.push('/settings'),
                    icon: const Icon(Icons.settings_outlined),
                  ),
                  IconButton(
                    tooltip: l10n.history,
                    onPressed: () => context.push('/history'),
                    icon: const Icon(Icons.history),
                  ),
                  _ThemeToggle(
                    onPressed: () {
                      final current = ref.read(themeModeProvider);
                      final next = switch (current) {
                        ThemeMode.light => 'dark',
                        ThemeMode.dark => 'light',
                        ThemeMode.system => 'dark',
                      };
                      ref.read(settingsProvider.notifier).setThemeMode(next);
                    },
                  ),
                ],
              ),
              destinations: [
                NavigationRailDestination(
                  icon: Icon(Icons.dashboard_outlined),
                  selectedIcon: Icon(Icons.dashboard),
                  label: Text(l10n.home),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.queue_music_outlined),
                  selectedIcon: Icon(Icons.queue_music),
                  label: Text(l10n.jobs),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.library_music_outlined),
                  selectedIcon: Icon(Icons.library_music),
                  label: Text(l10n.library),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.drive_file_rename_outline),
                  selectedIcon: Icon(Icons.drive_file_rename_outline),
                  label: Text(l10n.organize),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.health_and_safety_outlined),
                  selectedIcon: Icon(Icons.health_and_safety),
                  label: Text(l10n.integrity),
                ),
              ],
            ),
            const VerticalDivider(width: 1),
            Expanded(child: navigationShell),
          ],
        ),
      );
    }

    if (useDrawer) {
      return Scaffold(
        appBar: AppBar(
          title: Text(_titleForIndex(navigationShell.currentIndex, l10n)),
          actions: [
            IconButton(
              tooltip: l10n.history,
              onPressed: () => context.push('/history'),
              icon: const Icon(Icons.history),
            ),
            IconButton(
              tooltip: l10n.settings,
              onPressed: () => context.push('/settings'),
              icon: const Icon(Icons.settings_outlined),
            ),
            IconButton(
              tooltip: l10n.toggleTheme,
              onPressed: () {
                final current = ref.read(themeModeProvider);
                final next = switch (current) {
                  ThemeMode.light => 'dark',
                  ThemeMode.dark => 'light',
                  ThemeMode.system => 'dark',
                };
                ref.read(settingsProvider.notifier).setThemeMode(next);
              },
              icon: const Icon(Icons.brightness_6_outlined),
            ),
          ],
        ),
        drawer: NavigationDrawer(
          selectedIndex: navigationShell.currentIndex,
          onDestinationSelected: (index) {
            Navigator.of(context).pop();
            navigationShell.goBranch(index);
          },
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(16, 24, 16, 12),
              child: Text('آهنگ‌بان'),
            ),
            NavigationDrawerDestination(
              icon: Icon(Icons.dashboard_outlined),
              selectedIcon: Icon(Icons.dashboard),
              label: Text(l10n.home),
            ),
            NavigationDrawerDestination(
              icon: Icon(Icons.queue_music_outlined),
              selectedIcon: Icon(Icons.queue_music),
              label: Text(l10n.jobs),
            ),
            NavigationDrawerDestination(
              icon: Icon(Icons.library_music_outlined),
              selectedIcon: Icon(Icons.library_music),
              label: Text(l10n.library),
            ),
            NavigationDrawerDestination(
              icon: Icon(Icons.drive_file_rename_outline),
              selectedIcon: Icon(Icons.drive_file_rename_outline),
              label: Text(l10n.organize),
            ),
            NavigationDrawerDestination(
              icon: Icon(Icons.health_and_safety_outlined),
              selectedIcon: Icon(Icons.health_and_safety),
              label: Text(l10n.integrity),
            ),
          ],
        ),
        body: navigationShell,
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_titleForIndex(navigationShell.currentIndex, l10n)),
        actions: [
          IconButton(
            tooltip: l10n.history,
            onPressed: () => context.push('/history'),
            icon: const Icon(Icons.history),
          ),
          IconButton(
            tooltip: l10n.settings,
            onPressed: () => context.push('/settings'),
            icon: const Icon(Icons.settings_outlined),
          ),
          IconButton(
            tooltip: l10n.toggleTheme,
            onPressed: () {
              final current = ref.read(themeModeProvider);
              final next = switch (current) {
                ThemeMode.light => 'dark',
                ThemeMode.dark => 'light',
                ThemeMode.system => 'dark',
              };
              ref.read(settingsProvider.notifier).setThemeMode(next);
            },
            icon: const Icon(Icons.brightness_6_outlined),
          ),
        ],
      ),
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: navigationShell.goBranch,
        destinations: [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: l10n.home,
          ),
          NavigationDestination(
            icon: Icon(Icons.queue_music_outlined),
            selectedIcon: Icon(Icons.queue_music),
            label: l10n.jobs,
          ),
          NavigationDestination(
            icon: Icon(Icons.library_music_outlined),
            selectedIcon: Icon(Icons.library_music),
            label: l10n.library,
          ),
          NavigationDestination(
            icon: Icon(Icons.drive_file_rename_outline),
            selectedIcon: Icon(Icons.drive_file_rename_outline),
            label: l10n.organize,
          ),
          NavigationDestination(
            icon: Icon(Icons.health_and_safety_outlined),
            selectedIcon: Icon(Icons.health_and_safety),
            label: l10n.integrity,
          ),
        ],
      ),
    );
  }

  String _titleForIndex(int index, AppLocalizations l10n) {
    return switch (index) {
      0 => l10n.home,
      1 => l10n.jobs,
      2 => l10n.library,
      3 => l10n.organize,
      4 => l10n.integrity,
      _ => l10n.appName,
    };
  }
}

class _ThemeToggle extends StatelessWidget {
  const _ThemeToggle({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'Toggle theme',
      onPressed: onPressed,
      icon: const Icon(Icons.brightness_6_outlined),
    );
  }
}
