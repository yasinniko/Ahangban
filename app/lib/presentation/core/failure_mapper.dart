import 'package:app/core/errors/app_failure.dart';

/// Maps domain/infrastructure failures to user-facing copy.
abstract final class FailureMapper {
  static String toUserMessage(AppFailure failure) {
    return switch (failure) {
      ValidationFailure() => failure.message,
      NotFoundFailure() => failure.message,
      ConflictFailure() =>
        'Metadata conflict: ${failure.message}. No automatic overwrite applied.',
      PluginFailure(:final pluginId) => pluginId == null
          ? 'Provider error: ${failure.message}'
          : 'Provider ($pluginId) error: ${failure.message}',
      JobFailure() => 'Job error: ${failure.message}',
      CorruptionFailure() =>
          'Audio file appears corrupted: ${failure.message}',
      InfrastructureFailure() =>
        'Something went wrong while accessing local storage or the file system.',
      UnimplementedFailure() => 'This feature is not available yet.',
    };
  }
}
