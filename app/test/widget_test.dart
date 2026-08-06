import 'package:app/app.dart';
import 'package:app/domain/entities/job.dart';
import 'package:app/domain/entities/song.dart';
import 'package:app/presentation/providers/app_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Phase 4 shell shows job queue empty state', (tester) async {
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
        ],
        child: const MuseSyncApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Jobs'), findsWidgets);
    expect(find.text('Organize'), findsWidgets);
    expect(find.text('Integrity'), findsWidgets);
    expect(find.textContaining('No jobs yet'), findsOneWidget);
  });
}
