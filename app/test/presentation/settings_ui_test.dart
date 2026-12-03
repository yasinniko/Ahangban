import 'dart:io';

import 'package:app/core/logging/app_logger.dart';
import 'package:app/data/network/api_rate_limiter.dart';
import 'package:app/data/settings/drift_settings_repository.dart';
import 'package:app/data/settings/job_concurrency_controller.dart';
import 'package:app/db/app_database.dart';
import 'package:app/domain/entities/app_settings.dart';
import 'package:app/presentation/features/settings/settings_page.dart';
import 'package:app/presentation/providers/settings_providers.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _RecordingLogger extends AppLoggerBase {
  final List<String> logs = [];

  @override
  void debug(String message, {Object? error, StackTrace? stackTrace}) {
    logs.add('[DEBUG] $message');
  }

  @override
  void error(String message, {Object? error, StackTrace? stackTrace}) {
    logs.add('[ERROR] $message');
  }

  @override
  void performance(String message, {Duration? duration, Object? error}) {
    logs.add('[PERF] $message');
  }
}

void main() {
  group('Settings UI & Repository Tests', () {
    late Directory tempDir;
    late AppDatabase db;
    late _RecordingLogger logger;
    late DriftSettingsRepository settingsRepo;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('ahangban_settings_ui_');
      db = AppDatabase.forTesting(NativeDatabase.memory());
      logger = _RecordingLogger();

      settingsRepo = DriftSettingsRepository(db, logger);
    });

    tearDown(() async {
      await db.close();
      if (tempDir.existsSync()) {
        tempDir.deleteSync(recursive: true);
      }
    });

    ProviderContainer createContainer() {
      return ProviderContainer(
        overrides: [
          settingsRepositoryProvider.overrideWithValue(settingsRepo),
          jobConcurrencyControllerProvider.overrideWithValue(
            JobConcurrencyController(),
          ),
          apiRateLimiterProvider.overrideWithValue(ApiRateLimiter()),
        ],
      );
    }

    test(
      'DriftSettingsRepository saves and reloads all fields including libraryPath & AcoustID key',
      () async {
        const settings = AppSettings(
          themeMode: 'dark',
          parallelWorkerCount: 4,
          musicBrainzMinIntervalMs: 2000,
          acoustIdMinIntervalMs: 500,
          defaultFileNameTemplate: '%artist%/%album%/%title%',
          defaultRenameOnlyTemplate: '%artist% - %title%',
          acoustIdApiKey: 'SECRET_KEY_12345',
          libraryPath: '/my/music/folder',
        );

        await settingsRepo.save(settings).run();

        final loadResult = await settingsRepo.load().run();
        expect(loadResult.isRight(), true);
        final loaded = loadResult.toOption().toNullable()!;

        expect(loaded.themeMode, 'dark');
        expect(loaded.parallelWorkerCount, 4);
        expect(loaded.musicBrainzMinIntervalMs, 2000);
        expect(loaded.acoustIdMinIntervalMs, 500);
        expect(loaded.defaultFileNameTemplate, '%artist%/%album%/%title%');
        expect(loaded.acoustIdApiKey, 'SECRET_KEY_12345');
        expect(loaded.libraryPath, '/my/music/folder');
      },
    );

    test(
      'AcoustID Key is NEVER logged in plaintext when saving settings',
      () async {
        const key = 'SUPER_SECRET_ACOUSTID_KEY_9999';
        const settings = AppSettings(acoustIdApiKey: key);

        await settingsRepo.save(settings).run();

        // Assert key string never appears in any recorded log line
        for (final log in logger.logs) {
          expect(
            log.contains(key),
            false,
            reason: 'AcoustID key must never appear in logs!',
          );
        }
      },
    );

    testWidgets(
      'SettingsPage renders form, live template preview, and obscure key toggle',
      (tester) async {
        final container = createContainer();

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const MaterialApp(home: SettingsPage()),
          ),
        );

        // Load settings
        await tester.pumpAndSettle();

        // Verify fields exist
        expect(find.byKey(const Key('libraryPathField')), findsOneWidget);

        // Drag ListView down to expose remaining fields
        await tester.drag(find.byType(ListView), const Offset(0, -400));
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('acoustIdKeyField')), findsOneWidget);
        expect(find.byKey(const Key('fileNameTemplateField')), findsOneWidget);

        // Live template preview should be displayed for default template (%track% - %title%)
        expect(
          find.textContaining('Sample Preview: 01 - Bohemian Rhapsody.mp3'),
          findsOneWidget,
        );

        // Drag further to see Save button
        await tester.drag(find.byType(ListView), const Offset(0, -300));
        await tester.pumpAndSettle();

        final saveButtonFinder = find.byKey(const Key('saveSettingsButton'));
        expect(saveButtonFinder, findsOneWidget);
        final saveButton = tester.widget<ElevatedButton>(saveButtonFinder);
        expect(saveButton.onPressed, isNull);

        // Scroll back up to Library Path field
        await tester.drag(find.byType(ListView), const Offset(0, 700));
        await tester.pumpAndSettle();

        final pathField = find.byKey(const Key('libraryPathField'));
        await tester.enterText(pathField, tempDir.path);
        await tester.pumpAndSettle();

        // Drag down to Save button again
        await tester.drag(find.byType(ListView), const Offset(0, -700));
        await tester.pumpAndSettle();

        final updatedSaveButton = tester.widget<ElevatedButton>(
          saveButtonFinder,
        );
        expect(updatedSaveButton.onPressed, isNotNull);

        // Scroll to AcoustID Key field and test toggle
        await tester.drag(find.byType(ListView), const Offset(0, 300));
        await tester.pumpAndSettle();

        expect(
          find.byKey(const Key('toggleKeyVisibilityButton')),
          findsOneWidget,
        );
        await tester.tap(find.byKey(const Key('toggleKeyVisibilityButton')));
        await tester.pumpAndSettle();
      },
    );
  });
}
