import 'package:app/domain/dtos/analyzed_track.dart';

/// Scores which duplicate candidate is the highest quality keep.
///
/// Ranking signals (higher is better):
/// - Lossless formats dominate lossy
/// - Higher bitrate
/// - Richer metadata (title/artist/album/year/track/genre)
/// - Non-corrupted always beats corrupted
class DuplicateQualityResolver {
  const DuplicateQualityResolver();

  double score(AnalyzedTrack track) {
    final analysis = track.analysis;
    if (analysis.isCorrupted) {
      return -1000 + _metadataScore(track) * 0.01;
    }

    var score = 0.0;
    if (analysis.isLossless) {
      score += 1000;
    }
    score += (analysis.bitrateKbps ?? 0).clamp(0, 2000) / 2.0;
    score += _metadataScore(track) * 15;
    // Prefer slightly longer duration when bitrate equal (more complete encode).
    score += ((analysis.durationMs ?? track.song.durationMs ?? 0) / 60000.0)
        .clamp(0, 20);
    return score;
  }

  /// Returns the [AnalyzedTrack] with the highest quality score.
  AnalyzedTrack recommendKeep(List<AnalyzedTrack> tracks) {
    if (tracks.isEmpty) {
      throw ArgumentError('tracks cannot be empty');
    }
    return tracks.reduce((a, b) => score(a) >= score(b) ? a : b);
  }

  int _metadataScore(AnalyzedTrack track) {
    var n = 0;
    if (track.song.title.trim().isNotEmpty &&
        track.song.title.toLowerCase() != 'unknown title') {
      n++;
    }
    if ((track.effectiveArtist ?? '').trim().isNotEmpty) n++;
    if ((track.effectiveAlbum ?? '').trim().isNotEmpty) n++;
    if (track.song.year != null) n++;
    if (track.song.trackNumber != null) n++;
    if ((track.song.genre ?? '').trim().isNotEmpty) n++;
    return n;
  }
}
