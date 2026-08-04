import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'bootstrap/bootstrap.dart';
import 'core/logging/app_logger.dart';
import 'di/service_locator.dart';
import 'src/rust/frb_generated.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await RustLib.init();
  await configureDependencies();

  final result = await getIt<BootstrapUseCase>().call();
  result.match(
    (failure) => getIt<AppLogger>().error('Bootstrap failed', error: failure),
    (_) {},
  );

  runApp(const ProviderScope(child: MuseSyncApp()));
}
