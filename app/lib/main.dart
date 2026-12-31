import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'application/library_import_coordinator.dart';
import 'bootstrap/bootstrap.dart';
import 'core/logging/app_logger.dart';
import 'di/service_locator.dart';
import 'db/app_database.dart';
import 'src/rust/frb_generated.dart';

Future<void> main() async {
  final widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);

  try {
    await AppDatabase.acquireProcessLock();
  } catch (_) {
    FlutterNativeSplash.remove();
    runApp(
      const MaterialApp(
        home: Scaffold(
          body: Center(
            child: Text(
              'Library database is already in use or unavailable. Close the other instance and reopen.',
            ),
          ),
        ),
      ),
    );
    return;
  }
  await RustLib.init();
  await configureDependencies();

  final result = await getIt<BootstrapUseCase>().call();
  if (result.isLeft()) {
    result.match(
      (f) => getIt<AppLogger>().error('Bootstrap failed', error: f),
      (_) {},
    );
    FlutterNativeSplash.remove();
    runApp(
      const MaterialApp(
        home: Scaffold(
          body: Center(
            child: Text(
              'Library recovery failed. No background work was started. Reopen after reviewing the database.',
            ),
          ),
        ),
      ),
    );
    return;
  }

  FlutterNativeSplash.remove();
  runApp(const ProviderScope(child: MuseSyncApp()));
  unawaited(getIt<LibraryImportCoordinator>().kick());
}
