import 'package:app/app.dart';
import 'package:app/core/errors/app_failure.dart';
import 'package:app/data/network/api_rate_limiter.dart';
import 'package:app/data/settings/job_concurrency_controller.dart';
import 'package:app/domain/entities/app_settings.dart';
import 'package:app/domain/entities/dashboard_stats.dart';
import 'package:app/domain/entities/job.dart';
import 'package:app/domain/entities/song.dart';
import 'package:app/domain/repositories/i_settings_repository.dart';
import 'package:app/presentation/providers/app_providers.dart';
import 'package:app/presentation/providers/dashboard_providers.dart';
import 'package:app/presentation/providers/settings_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';

class _FakeSettingsRepository implements ISettingsRepository {
  @override
  AppTask<AppSettings> load() =>
      TaskEither.right(AppSettings.defaults);

  @override
  AppTask<AppSettings> save(AppSettings settings) =>
      TaskEither.right(settings);

  @override
  Stream<AppSettings> watch() => Stream.value(AppSettings.defaults);
}

void main() {
  testWidgets('Phase 10 shell shows Home dashboard', (tester) async {
    // Force mobile layout so NavigationBar destinations are visible.
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          jobsStreamProvider.overrideWith(
            (ref) => Stream<List<Job>>.value(const []),
          ),
          songsStreamProvider.overrideWith(
            (ref) => Stream<List<Song>>.value(const []),
          ),
          settingsRepositoryProvider.overrideWithValue(
            _FakeSettingsRepository(),
          ),
          jobConcurrencyControllerProvider.overrideWithValue(
            JobConcurrencyController(),
          ),
          apiRateLimiterProvider.overrideWithValue(ApiRateLimiter()),
          dashboardStatsProvider.overrideWith(
            (ref) => Stream.value(const DashboardStats()),
          ),
        ],
        child: const MuseSyncApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Home'), findsWidgets);
    expect(find.text('Dashboard'), findsOneWidget);
    expect(find.text('Jobs'), findsWidgets);
    expect(find.text('Organize'), findsWidgets);
    expect(find.text('Integrity'), findsWidgets);
    expect(find.text('Total Songs'), findsOneWidget);
  });
}
