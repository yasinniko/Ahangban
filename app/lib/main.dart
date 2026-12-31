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
import 'db/database_location.dart';
import 'src/rust/frb_generated.dart';

Future<void> main() async {
  final widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);

  try {
    final location = await AppDatabase.acquireProcessLock();
    if (location.mode == DatabaseStartupMode.ready) {
      await _startLibrary();
    } else {
      FlutterNativeSplash.remove();
      runApp(MaterialApp(home: _ConfirmLocation(location: location)));
    }
  } catch (_) {
    _showStartupStop();
  }
}

void _showStartupStop() {
  FlutterNativeSplash.remove();
  runApp(
    const MaterialApp(
      home: Scaffold(
        body: Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'Library startup stopped. The database is in use, unavailable, '
              'or its migration requires review. No background work was '
              'started. Do not delete any database or migration files.',
            ),
          ),
        ),
      ),
    ),
  );
}

Future<void> _startLibrary() async {
  await RustLib.init();
  await configureDependencies();

  final result = await getIt<BootstrapUseCase>().call();
  if (result.isLeft()) {
    result.match(
      (f) => getIt<AppLogger>().error('Bootstrap failed', error: f),
      (_) {},
    );
    _showStartupStop();
    return;
  }

  await AppDatabase.completeInitialization();
  FlutterNativeSplash.remove();
  runApp(const ProviderScope(child: MuseSyncApp()));
  unawaited(getIt<LibraryImportCoordinator>().kick());
}

/// No first-run storage choice is inferred from a missing temporary file.
/// An existing legacy database has already been copied logically and verified
/// before this confirmation; its original bytes remain in their old location.
class _ConfirmLocation extends StatefulWidget {
  const _ConfirmLocation({required this.location});
  final DatabaseLocation location;

  @override
  State<_ConfirmLocation> createState() => _ConfirmLocationState();
}

class _ConfirmLocationState extends State<_ConfirmLocation> {
  bool _busy = false;
  bool _declined = false;

  @override
  Widget build(BuildContext context) {
    final location = widget.location;
    final migration = location.mode == DatabaseStartupMode.confirmMigration;
    return Scaffold(
      appBar: AppBar(title: const Text('Library storage setup')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  migration
                      ? 'A verified copy of your existing library is ready.'
                      : 'No existing library was found at the old location.',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 16),
                const Text('Previous temporary location:'),
                SelectableText(location.legacyPath),
                const SizedBox(height: 12),
                const Text('New permanent application storage:'),
                SelectableText(location.path),
                const SizedBox(height: 16),
                Text(
                  migration
                      ? 'Confirm to use the verified copy. The previous database '
                            'and its files will be retained.'
                      : 'If you have used this app before, do not create a new '
                            'library until your previous database has been located. '
                            'Choose create only for a genuinely new library.',
                ),
                if (_declined) ...[
                  const SizedBox(height: 16),
                  const Text('Setup was not activated. Close this window.'),
                ],
                const SizedBox(height: 24),
                Wrap(
                  spacing: 16,
                  children: [
                    FilledButton(
                      onPressed: _busy || _declined
                          ? null
                          : () async {
                              if (_busy || _declined) return;
                              setState(() => _busy = true);
                              try {
                                await location.activate();
                                await _startLibrary();
                              } catch (_) {
                                _showStartupStop();
                              }
                            },
                      child: Text(
                        migration
                            ? 'Use verified library copy'
                            : 'Create new empty library',
                      ),
                    ),
                    OutlinedButton(
                      onPressed: _busy || _declined
                          ? null
                          : () async {
                              if (_busy || _declined) return;
                              setState(() => _busy = true);
                              try {
                                await location.close();
                                if (mounted) setState(() => _declined = true);
                              } catch (_) {
                                _showStartupStop();
                              }
                            },
                      child: const Text('Cancel setup'),
                    ),
                  ],
                ),
                if (_busy && !_declined) const LinearProgressIndicator(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
