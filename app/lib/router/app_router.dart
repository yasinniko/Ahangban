import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// GoRouter configuration for Phase 1.
///
/// No UI screens are built in this phase. The router is wired only so
/// navigation infrastructure is compile-ready for Phase 4.
final GoRouter appRouter = GoRouter(
  initialLocation: '/',
  routes: <RouteBase>[
    GoRoute(
      path: '/',
      builder: (BuildContext context, GoRouterState state) {
        return const Scaffold(
          body: Center(
            child: Text('MuseSync Phase 1 Foundation'),
          ),
        );
      },
    ),
  ],
);
