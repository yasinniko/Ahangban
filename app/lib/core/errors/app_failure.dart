import 'package:fpdart/fpdart.dart';

/// Base failure type for MuseSync (fpdart-friendly).
sealed class AppFailure {
  final String message;
  final Object? cause;

  const AppFailure(this.message, {this.cause});

  @override
  String toString() => '$runtimeType(message: $message, cause: $cause)';
}

class InfrastructureFailure extends AppFailure {
  const InfrastructureFailure(super.message, {super.cause});
}

class UnimplementedFailure extends AppFailure {
  const UnimplementedFailure(super.message, {super.cause});
}

class ValidationFailure extends AppFailure {
  const ValidationFailure(super.message, {super.cause});
}

class NotFoundFailure extends AppFailure {
  const NotFoundFailure(super.message, {super.cause});
}

class ConflictFailure extends AppFailure {
  const ConflictFailure(super.message, {super.cause});
}

class PluginFailure extends AppFailure {
  final String? pluginId;

  const PluginFailure(super.message, {this.pluginId, super.cause});
}

class CorruptionFailure extends AppFailure {
  const CorruptionFailure(super.message, {super.cause});
}

class JobFailure extends AppFailure {
  final String? jobId;

  const JobFailure(super.message, {this.jobId, super.cause});
}

/// Synchronous domain/application result.
typedef AppResult<T> = Either<AppFailure, T>;

/// Asynchronous domain/application result (preferred for repositories/plugins).
typedef AppTask<T> = TaskEither<AppFailure, T>;
