import 'package:app/domain/dtos/metadata_candidate.dart';
import 'package:app/domain/entities/song.dart';

enum MatchAction {
  /// Score > 95 — safe for automatic metadata repair job.
  autoRepair,

  /// Score in [80, 95] — present as suggestion, do not auto-write.
  suggest,

  /// Score < 80 — must be reviewed by the user.
  needsReview,
}

enum ConfidenceLevel {
  high,
  medium,
  low,
  ambiguous,
}

class MatchDecision {
  const MatchDecision({
    required this.candidate,
    required this.score,
    required this.action,
    this.level = ConfidenceLevel.medium,
    this.supportingEvidence = const [],
    this.conflictingEvidence = const [],
    this.reason = '',
  });

  final MetadataCandidate candidate;
  final int score;
  final MatchAction action;
  final ConfidenceLevel level;
  final List<String> supportingEvidence;
  final List<String> conflictingEvidence;
  final String reason;

  MatchDecision copyWith({
    MetadataCandidate? candidate,
    int? score,
    MatchAction? action,
    ConfidenceLevel? level,
    List<String>? supportingEvidence,
    List<String>? conflictingEvidence,
    String? reason,
  }) {
    return MatchDecision(
      candidate: candidate ?? this.candidate,
      score: score ?? this.score,
      action: action ?? this.action,
      level: level ?? this.level,
      supportingEvidence: supportingEvidence ?? this.supportingEvidence,
      conflictingEvidence: conflictingEvidence ?? this.conflictingEvidence,
      reason: reason ?? this.reason,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MatchDecision &&
          runtimeType == other.runtimeType &&
          candidate == other.candidate &&
          score == other.score &&
          action == other.action &&
          level == other.level;

  @override
  int get hashCode =>
      candidate.hashCode ^ score.hashCode ^ action.hashCode ^ level.hashCode;
}

/// Compares local song metadata (+ optional fingerprint evidence) to an online
/// candidate and returns a match score, evidence list, and confidence level.
class MetadataMatchScorer {
  const MetadataMatchScorer();

  static const versionKeywords = [
    'remix',
    'live',
    'remaster',
    'remastered',
    'acoustic',
    'cover',
    'instrumental',
    'unplugged',
    'demo',
  ];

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
    consider(
      _textSimilarity(localArtistName ?? local.artistName, candidate.artistName),
      25,
    );
    consider(
      _textSimilarity(localAlbumTitle ?? local.albumTitle, candidate.albumTitle),
      15,
    );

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
    int? candidateDurationMs,
  }) {
    final supporting = <String>[];
    final conflicting = <String>[];

    // 1. Version tags check
    final localVersions = _extractVersionKeywords(local.title);
    final candidateVersions = _extractVersionKeywords(candidate.title);
    final versionMismatch =
        localVersions.difference(candidateVersions).isNotEmpty ||
            candidateVersions.difference(localVersions).isNotEmpty;

    if (versionMismatch) {
      conflicting.add(
        'version_mismatch: local=$localVersions vs candidate=$candidateVersions',
      );
    }

    // 2. Title similarity
    final titleSim = _textSimilarity(local.title, candidate.title);
    if (titleSim != null && titleSim >= 0.85 && !versionMismatch) {
      supporting.add('title_match');
    } else if (titleSim != null && titleSim < 0.6) {
      conflicting.add('title_mismatch');
    }

    // 3. Artist similarity
    final artistSim = _textSimilarity(
      localArtistName ?? local.artistName,
      candidate.artistName,
    );
    if (artistSim != null && artistSim >= 0.85) {
      supporting.add('artist_match');
    } else if (artistSim != null && artistSim < 0.5) {
      conflicting.add('artist_mismatch');
    }

    // 4. Duration match
    final localDur = local.durationMs;
    final candDur = candidateDurationMs;
    if (localDur != null && candDur != null && localDur > 0 && candDur > 0) {
      final diffSecs = ((localDur - candDur).abs() / 1000.0).round();
      if (diffSecs <= 5) {
        supporting.add('duration_match (diff=${diffSecs}s)');
      } else {
        conflicting.add('duration_mismatch (diff=${diffSecs}s)');
      }
    }

    // 5. Independent proof (fingerprint or external ID)
    final hasFingerprintMatch =
        fingerprintScore != null && fingerprintScore >= 0.85;
    if (hasFingerprintMatch) {
      supporting.add(
        'acoustic_fingerprint_match (score=${(fingerprintScore * 100).round()}%)',
      );
    }

    final hasValidExternalId =
        candidate.externalId != null && candidate.externalId!.trim().isNotEmpty;
    if (hasValidExternalId) {
      supporting.add('valid_external_id_match (${candidate.externalId})');
    }

    var value = score(
      local: local,
      candidate: candidate,
      localArtistName: localArtistName,
      localAlbumTitle: localAlbumTitle,
      fingerprintScore: fingerprintScore,
    );

    if (versionMismatch && !hasFingerprintMatch) {
      value = (value * 0.6).round();
    }

    final hasTitleMatch = supporting.contains('title_match');
    final hasArtistMatch = supporting.contains('artist_match');
    final hasDurationMatch =
        supporting.any((e) => e.startsWith('duration_match'));
    final hasIndependentProof = hasFingerprintMatch || hasValidExternalId;

    ConfidenceLevel level;
    String reason;

    // Strict Rule: High Confidence ONLY when title, artist, duration, AND independent proof match.
    if (hasTitleMatch &&
        hasArtistMatch &&
        hasDurationMatch &&
        hasIndependentProof &&
        !versionMismatch &&
        value >= 85) {
      level = ConfidenceLevel.high;
      reason =
          'اطمینان بالا: تطبیق کامل عنوان، هنرمند، مدت زمان و دارای شاهد مستقل (فینگرپرینت یا شناسه معتبر)';
    } else if (hasTitleMatch && hasArtistMatch && !versionMismatch) {
      // Title + Artist match alone reaches AT MOST medium confidence!
      level = ConfidenceLevel.medium;
      reason =
          'اطمینان متوسط: تطبیق عنوان و خواننده به‌تنهایی بدون شاهد مستقل (فینگرپرینت یا شناسه معتبر)';
    } else if (versionMismatch ||
        conflicting.length > supporting.length ||
        value < 60) {
      level = ConfidenceLevel.low;
      reason = 'اطمینان پایین: ناهمخوانی تگ‌ها یا عدم وجود شواهد کافی';
    } else {
      level = ConfidenceLevel.medium;
      reason = 'تطبیق نسبی اطلاعات متاداده';
    }

    return MatchDecision(
      candidate: candidate,
      score: value,
      action: actionFor(value),
      level: level,
      supportingEvidence: supporting,
      conflictingEvidence: conflicting,
      reason: reason,
    );
  }

  Set<String> _extractVersionKeywords(String? text) {
    if (text == null || text.isEmpty) return const {};
    final lower = text.toLowerCase();
    return versionKeywords.where((kw) => lower.contains(kw)).toSet();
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
