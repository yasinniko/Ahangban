import 'dart:io';
import 'dart:ui' as ui;

import 'package:app/app.dart';
import 'package:app/bootstrap/bootstrap.dart';
import 'package:app/di/service_locator.dart';
import 'package:app/domain/entities/song.dart';
import 'package:app/domain/repositories/i_music_library_repository.dart';
import 'package:app/domain/repositories/i_settings_repository.dart';
import 'package:app/router/app_router.dart';
import 'package:app/src/rust/frb_generated.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

Future<void> main() async {
  final output = Platform.environment['AHANGBAN_SCREENSHOT_DIR'];
  final captureLocale =
      Platform.environment['AHANGBAN_CAPTURE_LOCALE'] ?? 'system';
  final profile = Platform.environment['APPDATA'];
  if (output == null ||
      profile == null ||
      p.basename(profile) != 'ahangban-capture-profile' ||
      !const {'system', 'en', 'fa'}.contains(captureLocale)) {
    throw StateError(
      'Launch the gallery runner with its isolated capture profile',
    );
  }
  WidgetsFlutterBinding.ensureInitialized();
  await RustLib.init();
  await configureDependencies();
  final boot = await getIt<BootstrapUseCase>().call();
  if (boot.isLeft()) throw StateError(boot.toString());

  // Capture runs use the same persisted settings path as the app, while the
  // explicit locale option makes English/Persian screenshots reproducible.
  if (captureLocale != 'system') {
    final settings = await getIt<ISettingsRepository>().load().run();
    final current = settings.match(
      (failure) => throw StateError(failure.toString()),
      (value) => value,
    );
    final saved = await getIt<ISettingsRepository>()
        .save(current.copyWith(locale: captureLocale))
        .run();
    if (saved.isLeft()) throw StateError(saved.toString());
  }

  for (final song in const [
    Song(
      id: '1',
      filePath: r'C:\Demo Library\باران.flac',
      title: 'باران',
      artistName: 'گروه نمونه',
      albumTitle: 'شب‌های تهران',
    ),
    Song(
      id: '2',
      filePath: r'C:\Demo Library\Blue Hour.wav',
      title: 'Blue Hour',
      artistName: 'Demo Ensemble',
      albumTitle: 'Evening Sessions',
    ),
  ]) {
    final saved = await getIt<IMusicLibraryRepository>().upsertSong(song).run();
    if (saved.isLeft()) throw StateError(saved.toString());
  }

  final boundaryKey = GlobalKey();
  runApp(
    RepaintBoundary(
      key: boundaryKey,
      child: const ProviderScope(child: MuseSyncApp()),
    ),
  );
  final directory = await Directory(output).create(recursive: true);
  const pages = {
    'dashboard': '/home',
    'library': '/library',
    'queue': '/jobs',
    'organize': '/organize',
    'integrity': '/integrity',
    'settings': '/settings',
  };
  await WidgetsBinding.instance.endOfFrame;
  for (final page in pages.entries) {
    appRouter.go(page.value);
    await Future<void>.delayed(const Duration(milliseconds: 750));
    await WidgetsBinding.instance.endOfFrame;
    final boundary =
        boundaryKey.currentContext!.findRenderObject()!
            as RenderRepaintBoundary;
    final image = await boundary.toImage();
    try {
      final png = (await image.toByteData(format: ui.ImageByteFormat.png))!;
      await File(p.join(directory.path, '${page.key}.png')).writeAsBytes(
        png.buffer.asUint8List(png.offsetInBytes, png.lengthInBytes),
        flush: true,
      );
    } finally {
      image.dispose();
    }
  }
  exit(0);
}
