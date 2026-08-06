import 'package:app/presentation/features/integrity/integrity_hub_page.dart';
import 'package:app/presentation/features/jobs/job_queue_page.dart';
import 'package:app/presentation/features/library/library_page.dart';
import 'package:app/presentation/features/organize/smart_preview_page.dart';
import 'package:app/presentation/features/organize/template_builder_page.dart';
import 'package:app/presentation/shell/app_shell.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey =
    GlobalKey<NavigatorState>(debugLabel: 'root');

/// Application router with adaptive shell branches.
final GoRouter appRouter = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: '/jobs',
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return AppShell(navigationShell: navigationShell);
      },
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/jobs',
              name: 'jobs',
              builder: (context, state) => const JobQueuePage(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/library',
              name: 'library',
              builder: (context, state) => const LibraryPage(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/organize',
              name: 'organize',
              builder: (context, state) => const TemplateBuilderPage(),
              routes: [
                GoRoute(
                  path: 'preview',
                  name: 'organize-preview',
                  builder: (context, state) => const SmartPreviewPage(),
                ),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/integrity',
              name: 'integrity',
              builder: (context, state) => const IntegrityHubPage(),
            ),
          ],
        ),
      ],
    ),
  ],
);
