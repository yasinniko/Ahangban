import 'package:app/core/errors/app_failure.dart';
import 'package:app/domain/dtos/metadata_candidate.dart';
import 'package:app/domain/entities/song.dart';
import 'package:app/domain/services/confidence_resolver.dart';
import 'package:app/domain/services/metadata_match_scorer.dart';
import 'package:app/domain/value_objects/confidence_score.dart';
import 'package:fpdart/fpdart.dart';

/// Wires [MetadataMatchScorer] + [ConfidenceResolver] into enrichment policy.
///
/// - score < 80 → needsReview (never auto-write)
/// - score in [80, 95] → suggest
/// - score > 95 → autoRepair (also must pass ConfidenceResolver @ 0.95)
class MetadataEnrichmentPolicy {
  MetadataEnrichmentPolicy({
    MetadataMatchScorer? scorer,
    ConfidenceResolver? resolver,
  })  : _scorer = scorer ?? const MetadataMatchScorer(),
        _resolver = resolver ??
            const ConfidenceResolver(autoApplyThreshold: 0.95);

  final MetadataMatchScorer _scorer;
  final ConfidenceResolver _resolver;

  /// Rank candidates and return the preferred decision.
  AppResult<MatchDecision> evaluate({
    required Song local,
    required List<MetadataCandidate> candidates,
    String? localArtistName,
    String? localAlbumTitle,
    double? fingerprintScore,
  }) {
    if (candidates.isEmpty) {
      return const Left(ConflictFailure('No candidates to evaluate'));
    }

    final decisions = candidates
        .map(
          (c) => _scorer.decide(
            local: local,
            candidate: c,
            localArtistName: localArtistName,
            localAlbumTitle: localAlbumTitle,
            fingerprintScore: fingerprintScore,
          ),
        )
        .toList()
      ..sort((a, b) => b.score.compareTo(a.score));

    final best = decisions.first;

    if (best.action != MatchAction.autoRepair) {
      return Right(best);
    }

    final asConfidence = candidates
        .map(
          (c) => c.copyWith(
            confidence: ConfidenceScore(
              value: _scorer
                      .score(
                        local: local,
                        candidate: c,
                        localArtistName: localArtistName,
                        localAlbumTitle: localAlbumTitle,
                        fingerprintScore: fingerprintScore,
                      )
                      .toDouble() /
                  100.0,
            ),
          ),
        )
        .toList();

    final resolved = _resolver.resolveBest(asConfidence);
    return resolved.match(
      (_) => Right(best.copyWith(action: MatchAction.needsReview)),
      (_) => Right(best),
    );
  }
}
