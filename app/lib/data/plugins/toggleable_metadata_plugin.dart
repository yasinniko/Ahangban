import 'package:app/core/errors/app_failure.dart';
import 'package:fpdart/fpdart.dart';

/// Shared enable/disable state for independently toggleable plugins.
abstract class ToggleableMetadataPlugin {
  bool _enabled = true;

  bool get isEnabled => _enabled;

  AppTask<Unit> setEnabled(bool enabled) {
    return TaskEither(() async {
      _enabled = enabled;
      return const Right(unit);
    });
  }

  AppFailure disabledFailure(String pluginId) {
    return PluginFailure(
      'Plugin is disabled',
      pluginId: pluginId,
    );
  }
}
