import 'package:fpdart/fpdart.dart';

/// Base failure type for the app (fpdart-friendly).
sealed class AppFailure {
  final String message;
  final Object? cause;

  const AppFailure(this.message, {this.cause});

  @override
  String toString() => 'AppFailure(message: $message, cause: $cause)';
}

class InfrastructureFailure extends AppFailure {
  const InfrastructureFailure(super.message, {super.cause});
}

class UnimplementedFailure extends AppFailure {
  const UnimplementedFailure(super.message, {super.cause});
}

typedef AppResult<T> = Either<AppFailure, T>;

