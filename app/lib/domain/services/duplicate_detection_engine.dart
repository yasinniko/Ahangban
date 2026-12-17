import 'package:app/domain/dtos/analyzed_track.dart';
import 'package:app/domain/entities/duplicate_group.dart';
import 'package:app/domain/services/duplicate_quality_resolver.dart';
import 'package:uuid/uuid.dart';

/// Tiered duplicate detection using evidence buckets and sorted duration ranges.
///
/// Tiers (highest confidence first):
/// 1. Identical [AudioAnalysis.audioPayloadSha256] (tags stripped in Rust)
/// 2. Identical acoustic fingerprint
/// 3. Duration within [durationToleranceMs] and equal bitrate
/// 4. Normalized title+artist+album+track metadata
class DuplicateDetectionEngine {
  DuplicateDetectionEngine({
    DuplicateQualityResolver? qualityResolver,
    this.durationToleranceMs = 2000,
    Uuid? uuid,
  }) : _quality = qualityResolver ?? const DuplicateQualityResolver(),
       _uuid = uuid ?? const Uuid();

  final DuplicateQualityResolver _quality;
  final int durationToleranceMs;
  final Uuid _uuid;

  List<DuplicateGroup> detect(List<AnalyzedTrack> tracks) {
    if (tracks.length < 2) {
      return const [];
    }

    final groups = <DuplicateGroup>[];
    final assigned = <String>{};
    final now = DateTime.now().toUtc();

    void addGroup(
      List<AnalyzedTrack> members,
      DuplicateMatchStrategy strategy,
    ) {
      if (members.length < 2) return;
      final keep = _quality.recommendKeep(members);
      assigned.addAll(members.map((member) => member.song.id));
      groups.add(
        DuplicateGroup(
          id: _uuid.v4(),
          matchStrategy: strategy,
          recommendedSongId: keep.song.id,
          members: [
            for (final member in members)
              DuplicateGroupMember(
                songId: member.song.id,
                qualityScore: _quality.score(member),
                isRecommended: member.song.id == keep.song.id,
              ),
          ],
          createdAt: now,
        ),
      );
    }

    void groupByKey(
      String? Function(AnalyzedTrack) keyOf,
      DuplicateMatchStrategy strategy,
    ) {
      final buckets = <String, List<AnalyzedTrack>>{};
      for (final track in tracks) {
        if (assigned.contains(track.song.id)) continue;
        final key = keyOf(track);
        if (key == null || key.isEmpty) continue;
        buckets.putIfAbsent(key, () => []).add(track);
      }
      for (final members in buckets.values) {
        addGroup(members, strategy);
      }
    }

    // Keep evidence tiers separate so a weaker edge cannot enlarge an exact
    // group or change the evidence shown for any member.
    groupByKey(
      (track) => track.analysis.audioPayloadSha256,
      DuplicateMatchStrategy.audioHash,
    );
    groupByKey((track) {
      final fingerprint = track.analysis.acousticFingerprint;
      return fingerprint == '0' ? null : fingerprint;
    }, DuplicateMatchStrategy.fingerprint);

    final byBitrate = <int, List<({AnalyzedTrack track, int duration})>>{};
    for (final track in tracks) {
      if (assigned.contains(track.song.id)) continue;
      final bitrate = track.analysis.bitrateKbps;
      final duration = track.analysis.durationMs ?? track.song.durationMs;
      if (bitrate == null || duration == null) continue;
      byBitrate.putIfAbsent(bitrate, () => []).add((
        track: track,
        duration: duration,
      ));
    }
    for (final bucket in byBitrate.values) {
      bucket.sort((a, b) => a.duration.compareTo(b.duration));
      var start = 0;
      while (start < bucket.length) {
        var end = start + 1;
        while (end < bucket.length &&
            bucket[end].duration - bucket[start].duration <=
                durationToleranceMs) {
          end++;
        }
        addGroup([
          for (var i = start; i < end; i++) bucket[i].track,
        ], DuplicateMatchStrategy.durationBitrate);
        start = end;
      }
    }

    groupByKey(_metadataKey, DuplicateMatchStrategy.metadata);
    return groups;
  }

  String? _metadataKey(AnalyzedTrack t) {
    final title = t.song.title.trim().toLowerCase();
    final artist = (t.effectiveArtist ?? '').trim().toLowerCase();
    if (title.isEmpty || artist.isEmpty) return null;
    if (title == 'unknown title' || artist == 'unknown artist') return null;
    final album = (t.effectiveAlbum ?? '').trim().toLowerCase();
    final track = t.song.trackNumber?.toString() ?? '';
    return '$artist|$album|$title|$track';
  }
}
