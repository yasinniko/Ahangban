import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:fpdart/fpdart.dart';

import '../../core/errors/app_failure.dart';

part 'confidence_score.freezed.dart';

/// Confidence in `[0.0, 1.0]` for conflict resolution decisions.
@freezed
abstract class ConfidenceScore with _$ConfidenceScore {
  const ConfidenceScore._();

  const factory ConfidenceScore({
    required double value,
  }) = _ConfidenceScore;

  /// Creates a validated score; returns [ValidationFailure] if out of range.
  static AppResult<ConfidenceScore> create(double value) {
    if (value < 0.0 || value > 1.0) {
      return Left(
        ValidationFailure(
          'ConfidenceScore must be between 0.0 and 1.0 inclusive (got $value)',
        ),
      );
    }
    return Right(ConfidenceScore(value: value));
  }

  bool meetsThreshold(double threshold) => value >= threshold;
}
