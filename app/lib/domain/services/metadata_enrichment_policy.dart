import 'package:app/core/errors/app_failure.dart';
import 'package:app/domain/dtos/metadata_candidate.dart';
import 'package:app/domain/entities/song.dart';
import 'package:app/domain/services/confidence_resolver.dart';
import 'package:app/domain/services/metadata_match_scorer.dart';
import 'package:app/domain/value_objects/confidence_score.dart';
import 'package:fpdart/fpdart.dart';

/// Wires [MetadataMatchScorer] + [ConfidenceResolver] into enrichment policy.
///
/// Handles Section 4 ranking and ambiguity rules:
/// - Ambiguous status when >1 candidates exist with insufficient differentiating proof.
/// - High Confidence ONLY when title, artist, duration, and independent proof match.
/// - Title and artist match ALONE reaches at most Medium Confidence.
/// - Live/remix/remaster versions not unified without explicit evidence.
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

    var best = decisions.first;

    // Check for Ambiguity (Section 4 Rule 1)
    if (decisions.length > 1) {
      final rival = decisions[1];
      final gap = best.score - rival.score;
      final titleOrArtistConflict =
          best.candidate.title != rival.candidate.title ||
              best.candidate.artistName != rival.candidate.artistName;

      final hasFingerprintProof =
          fingerprintScore != null && fingerprintScore >= 0.85;

      if (titleOrArtistConflict && gap < 12 && !hasFingerprintProof) {
        best = best.copyWith(
          level: ConfidenceLevel.ambiguous,
          action: MatchAction.needsReview,
          reason:
              'وضعیت مبهم: بیش از یک نتیجه ممکن وجود دارد و مدرک کافی برای انتخاب یکی نیست.',
        );
        return Right(best);
      }
    }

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
      (_) => Right(
        best.copyWith(
          action: MatchAction.needsReview,
          level: best.level == ConfidenceLevel.high
              ? ConfidenceLevel.medium
              : best.level,
        ),
      ),
      (_) => Right(best),
    );
  }
}
