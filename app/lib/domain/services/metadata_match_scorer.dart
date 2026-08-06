import 'package:app/domain/dtos/metadata_candidate.dart';
import 'package:app/domain/entities/song.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'metadata_match_scorer.freezed.dart';

enum MatchAction {
  /// Score > 95 — safe for automatic metadata repair job.
  autoRepair,

  /// Score in [80, 95] — present as suggestion, do not auto-write.
  suggest,

  /// Score < 80 — must be reviewed by the user.
  needsReview,
}

@freezed
abstract class MatchDecision with _$MatchDecision {
  const factory MatchDecision({
    required MetadataCandidate candidate,
    /// Integer score in `[0, 100]`.
    required int score,
    required MatchAction action,
  }) = _MatchDecision;
}

/// Compares local song metadata (+ optional fingerprint evidence) to an online
/// candidate and returns a 0–100 match score.
class MetadataMatchScorer {
  const MetadataMatchScorer();

  int score({
    required Song local,
    required MetadataCandidate candidate,
    String? localArtistName,
    String? localAlbumTitle,
    double? fingerprintScore,
  }) {
    var total = 0.0;
    var weight = 0.0;

    void consider(double? similarity, double w) {
      if (similarity == null) {
        return;
      }
      total += similarity * w;
      weight += w;
    }

    consider(_textSimilarity(local.title, candidate.title), 35);
    consider(_textSimilarity(localArtistName, candidate.artistName), 25);
    consider(_textSimilarity(localAlbumTitle, candidate.albumTitle), 15);

    if (local.year != null && candidate.year != null) {
      consider(local.year == candidate.year ? 1.0 : 0.0, 10);
    }
    if (local.trackNumber != null && candidate.trackNumber != null) {
      consider(local.trackNumber == candidate.trackNumber ? 1.0 : 0.0, 5);
    }

    consider(candidate.confidence.value, 20);

    if (fingerprintScore != null) {
      consider(fingerprintScore.clamp(0.0, 1.0), 40);
    }

    if (weight == 0) {
      return 0;
    }
    return ((total / weight) * 100).round().clamp(0, 100);
  }

  MatchAction actionFor(int score) {
    if (score > 95) {
      return MatchAction.autoRepair;
    }
    if (score < 80) {
      return MatchAction.needsReview;
    }
    return MatchAction.suggest;
  }

  MatchDecision decide({
    required Song local,
    required MetadataCandidate candidate,
    String? localArtistName,
    String? localAlbumTitle,
    double? fingerprintScore,
  }) {
    final value = score(
      local: local,
      candidate: candidate,
      localArtistName: localArtistName,
      localAlbumTitle: localAlbumTitle,
      fingerprintScore: fingerprintScore,
    );
    return MatchDecision(
      candidate: candidate,
      score: value,
      action: actionFor(value),
    );
  }

  double? _textSimilarity(String? a, String? b) {
    if (a == null || b == null) {
      return null;
    }
    final left = _normalize(a);
    final right = _normalize(b);
    if (left.isEmpty || right.isEmpty) {
      return null;
    }
    if (left == right) {
      return 1.0;
    }
    if (left.contains(right) || right.contains(left)) {
      return 0.85;
    }
    final leftTokens = left.split(' ').where((t) => t.isNotEmpty).toSet();
    final rightTokens = right.split(' ').where((t) => t.isNotEmpty).toSet();
    if (leftTokens.isEmpty || rightTokens.isEmpty) {
      return 0.0;
    }
    final intersection = leftTokens.intersection(rightTokens).length;
    final union = leftTokens.union(rightTokens).length;
    return intersection / union;
  }

  String _normalize(String value) =>
      value.trim().toLowerCase().replaceAll(RegExp(r'[^a-z0-9\s]'), '');
}
