import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/ui_message.dart';
import '../theme/app_theme.dart';

class AppShell extends ConsumerWidget {
  const AppShell({
    required this.navigationShell,
    super.key,
  });

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
              trailing: _ThemeToggle(onPressed: () {
                ref.read(themeModeProvider.notifier).toggleLightDark();
              }),
              destinations: const [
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
              tooltip: 'Toggle theme',
              onPressed: () =>
                  ref.read(themeModeProvider.notifier).toggleLightDark(),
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
              child: Text('MuseSync'),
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
            tooltip: 'Toggle theme',
            onPressed: () =>
                ref.read(themeModeProvider.notifier).toggleLightDark(),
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
      0 => 'Operations Queue',
      1 => 'Library',
      2 => 'Organize',
      3 => 'Integrity',
      _ => 'MuseSync',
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
