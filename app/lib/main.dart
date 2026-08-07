import 'package:flutter/material.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'bootstrap/bootstrap.dart';
import 'core/logging/app_logger.dart';
import 'di/service_locator.dart';
import 'src/rust/frb_generated.dart';

Future<void> main() async {
  final widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);

  await RustLib.init();
  await configureDependencies();

  final result = await getIt<BootstrapUseCase>().call();
  result.match(
    (failure) => getIt<AppLogger>().error('Bootstrap failed', error: failure),
    (_) {},
  );

  FlutterNativeSplash.remove();
  runApp(const ProviderScope(child: MuseSyncApp()));
}
