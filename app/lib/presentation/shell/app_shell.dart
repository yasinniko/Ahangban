import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/ui_message.dart';
import '../providers/settings_providers.dart';
import '../theme/app_theme.dart';

class AppShell extends ConsumerWidget {
  const AppShell({
    required this.navigationShell,
    super.key,
  });

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
            backgroundColor:
                next.isError ? Theme.of(context).colorScheme.error : null,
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
                    tooltip: 'Settings',
                    onPressed: () => context.push('/settings'),
                    icon: const Icon(Icons.settings_outlined),
                  ),
                  IconButton(
                    tooltip: 'History & Logs',
                    onPressed: () => context.push('/history'),
                    icon: const Icon(Icons.history),
                  ),
                  _ThemeToggle(onPressed: () {
                    final current = ref.read(themeModeProvider);
                    final next = switch (current) {
                      ThemeMode.light => 'dark',
                      ThemeMode.dark => 'light',
                      ThemeMode.system => 'dark',
                    };
                    ref.read(settingsProvider.notifier).setThemeMode(next);
                  }),
                ],
              ),
              destinations: const [
                NavigationRailDestination(
                  icon: Icon(Icons.dashboard_outlined),
                  selectedIcon: Icon(Icons.dashboard),
                  label: Text('Home'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.queue_music_outlined),
                  selectedIcon: Icon(Icons.queue_music),
                  label: Text('Jobs'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.library_music_outlined),
                  selectedIcon: Icon(Icons.library_music),
                  label: Text('Library'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.drive_file_rename_outline),
                  selectedIcon: Icon(Icons.drive_file_rename_outline),
                  label: Text('Organize'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.health_and_safety_outlined),
                  selectedIcon: Icon(Icons.health_and_safety),
                  label: Text('Integrity'),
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
          title: Text(_titleForIndex(navigationShell.currentIndex)),
          actions: [
            IconButton(
              tooltip: 'History & Logs',
              onPressed: () => context.push('/history'),
              icon: const Icon(Icons.history),
            ),
            IconButton(
              tooltip: 'Settings',
              onPressed: () => context.push('/settings'),
              icon: const Icon(Icons.settings_outlined),
            ),
            IconButton(
              tooltip: 'Toggle theme',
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
          children: const [
            Padding(
              padding: EdgeInsets.fromLTRB(16, 24, 16, 12),
              child: Text('آهنگ‌بان'),
            ),
            NavigationDrawerDestination(
              icon: Icon(Icons.dashboard_outlined),
              selectedIcon: Icon(Icons.dashboard),
              label: Text('Home'),
            ),
            NavigationDrawerDestination(
              icon: Icon(Icons.queue_music_outlined),
              selectedIcon: Icon(Icons.queue_music),
              label: Text('Operations Queue'),
            ),
            NavigationDrawerDestination(
              icon: Icon(Icons.library_music_outlined),
              selectedIcon: Icon(Icons.library_music),
              label: Text('Library'),
            ),
            NavigationDrawerDestination(
              icon: Icon(Icons.drive_file_rename_outline),
              selectedIcon: Icon(Icons.drive_file_rename_outline),
              label: Text('Organize'),
            ),
            NavigationDrawerDestination(
              icon: Icon(Icons.health_and_safety_outlined),
              selectedIcon: Icon(Icons.health_and_safety),
              label: Text('Integrity'),
            ),
          ],
        ),
        body: navigationShell,
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_titleForIndex(navigationShell.currentIndex)),
        actions: [
          IconButton(
            tooltip: 'History & Logs',
            onPressed: () => context.push('/history'),
            icon: const Icon(Icons.history),
          ),
          IconButton(
            tooltip: 'Settings',
            onPressed: () => context.push('/settings'),
            icon: const Icon(Icons.settings_outlined),
          ),
          IconButton(
            tooltip: 'Toggle theme',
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
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.queue_music_outlined),
            selectedIcon: Icon(Icons.queue_music),
            label: 'Jobs',
          ),
          NavigationDestination(
            icon: Icon(Icons.library_music_outlined),
            selectedIcon: Icon(Icons.library_music),
            label: 'Library',
          ),
          NavigationDestination(
            icon: Icon(Icons.drive_file_rename_outline),
            selectedIcon: Icon(Icons.drive_file_rename_outline),
            label: 'Organize',
          ),
          NavigationDestination(
            icon: Icon(Icons.health_and_safety_outlined),
            selectedIcon: Icon(Icons.health_and_safety),
            label: 'Integrity',
          ),
        ],
      ),
    );
  }

  String _titleForIndex(int index) {
    return switch (index) {
      0 => 'Home',
      1 => 'Operations Queue',
      2 => 'Library',
      3 => 'Organize',
      4 => 'Integrity',
      _ => 'آهنگ‌بان',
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
