import 'package:fpdart/fpdart.dart';

import '../../core/errors/app_failure.dart';
import '../dtos/metadata_candidate.dart';
import '../value_objects/confidence_score.dart';

/// Pure domain conflict-resolution helper.
///
/// Never auto-selects a candidate below [autoApplyThreshold].
class ConfidenceResolver {
  const ConfidenceResolver({
    this.autoApplyThreshold = 0.85,
  });

  /// Minimum confidence required before automatic overwrite is allowed.
  final double autoApplyThreshold;

  /// Picks the highest-confidence candidate if it meets the threshold.
  ///
  /// Returns [ConflictFailure] when candidates disagree below threshold or
  /// when the list is empty.
  AppResult<MetadataCandidate> resolveBest(List<MetadataCandidate> candidates) {
    if (candidates.isEmpty) {
      return const Left(
        ConflictFailure('No metadata candidates available for resolution'),
      );
    }

    final sorted = [...candidates]
      ..sort((a, b) => b.confidence.value.compareTo(a.confidence.value));

    final best = sorted.first;
    if (!best.confidence.meetsThreshold(autoApplyThreshold)) {
      return Left(
        ConflictFailure(
          'Best candidate confidence ${best.confidence.value} '
          'is below auto-apply threshold $autoApplyThreshold',
        ),
      );
    }

    // If a close rival exists from another provider, treat as conflict.
    if (sorted.length > 1) {
      final rival = sorted[1];
      final gap = best.confidence.value - rival.confidence.value;
      final titlesConflict = _normalized(best.title) != _normalized(rival.title) ||
          _normalized(best.artistName) != _normalized(rival.artistName);

      if (titlesConflict && gap < 0.1) {
        return Left(
          ConflictFailure(
            'Providers disagree with insufficient confidence margin '
            '(best=${best.providerId}:${best.confidence.value}, '
            'rival=${rival.providerId}:${rival.confidence.value})',
          ),
        );
      }
    }

    return Right(best);
  }

  /// Weighted average confidence across providers for the same field value.
  AppResult<ConfidenceScore> aggregateAgreement({
    required List<ConfidenceScore> scores,
  }) {
    if (scores.isEmpty) {
      return const Left(
        ValidationFailure('Cannot aggregate an empty confidence list'),
      );
    }

    final sum = scores.fold<double>(0, (acc, s) => acc + s.value);
    return ConfidenceScore.create(sum / scores.length);
  }

  String _normalized(String? value) => (value ?? '').trim().toLowerCase();
}
