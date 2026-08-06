import 'package:app/core/errors/app_failure.dart';
import 'package:app/domain/entities/app_settings.dart';

/// Persistent settings contract (Drift-backed key/value).
abstract class ISettingsRepository {
  AppTask<AppSettings> load();

  AppTask<AppSettings> save(AppSettings settings);

  /// Emits whenever any settings key changes.
  Stream<AppSettings> watch();
}
