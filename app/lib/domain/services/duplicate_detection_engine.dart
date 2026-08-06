import 'package:app/domain/dtos/analyzed_track.dart';
import 'package:app/domain/entities/duplicate_group.dart';
import 'package:app/domain/services/duplicate_quality_resolver.dart';
import 'package:uuid/uuid.dart';

/// Tiered duplicate detection using hash maps (avoids O(n²) on large libraries).
///
/// Tiers (highest confidence first):
/// 1. Identical [AudioAnalysis.audioPayloadSha256] (tags stripped in Rust)
/// 2. Identical acoustic fingerprint
/// 3. Duration ±[durationToleranceMs] + equal bitrate (+ soft metadata)
/// 4. Normalized title+artist+album+track metadata
class DuplicateDetectionEngine {
  DuplicateDetectionEngine({
    DuplicateQualityResolver? qualityResolver,
    this.durationToleranceMs = 2000,
    Uuid? uuid,
  })  : _quality = qualityResolver ?? const DuplicateQualityResolver(),
        _uuid = uuid ?? const Uuid();

  final DuplicateQualityResolver _quality;
  final int durationToleranceMs;
  final Uuid _uuid;

  List<DuplicateGroup> detect(List<AnalyzedTrack> tracks) {
    if (tracks.length < 2) {
      return const [];
    }

    final parent = <String, String>{
      for (final t in tracks) t.song.id: t.song.id,
    };
    final strategyOf = <String, DuplicateMatchStrategy>{};

    String find(String id) {
      var cur = id;
      while (parent[cur] != cur) {
        parent[cur] = parent[parent[cur]!]!;
        cur = parent[cur]!;
      }
      return cur;
    }

    void union(String a, String b, DuplicateMatchStrategy strategy) {
      final ra = find(a);
      final rb = find(b);
      if (ra == rb) {
        return;
      }
      parent[rb] = ra;
      // Keep the stronger strategy already on the root when present.
      final existing = strategyOf[ra];
      if (existing == null || _rank(strategy) > _rank(existing)) {
        strategyOf[ra] = strategy;
      }
    }

    // Tier 1: audio payload hash
    final byHash = <String, List<AnalyzedTrack>>{};
    for (final t in tracks) {
      final hash = t.analysis.audioPayloadSha256;
      if (hash == null || hash.isEmpty) continue;
      byHash.putIfAbsent(hash, () => []).add(t);
    }
    for (final group in byHash.values) {
      if (group.length < 2) continue;
      for (var i = 1; i < group.length; i++) {
        union(group.first.song.id, group[i].song.id, DuplicateMatchStrategy.audioHash);
      }
    }

    // Tier 2: fingerprint
    final byFp = <String, List<AnalyzedTrack>>{};
    for (final t in tracks) {
      final fp = t.analysis.acousticFingerprint;
      if (fp == null || fp.isEmpty || fp == '0') continue;
      byFp.putIfAbsent(fp, () => []).add(t);
    }
    for (final group in byFp.values) {
      if (group.length < 2) continue;
      for (var i = 1; i < group.length; i++) {
        union(
          group.first.song.id,
          group[i].song.id,
          DuplicateMatchStrategy.fingerprint,
        );
      }
    }

    // Tier 3: duration buckets + bitrate (O(n * bucket))
    final byDurationBucket = <int, List<AnalyzedTrack>>{};
    for (final t in tracks) {
      final duration = t.analysis.durationMs ?? t.song.durationMs;
      if (duration == null) continue;
      final bucket = duration ~/ durationToleranceMs;
      byDurationBucket.putIfAbsent(bucket, () => []).add(t);
      byDurationBucket.putIfAbsent(bucket + 1, () => []).add(t);
    }
    for (final bucketTracks in byDurationBucket.values) {
      for (var i = 0; i < bucketTracks.length; i++) {
        for (var j = i + 1; j < bucketTracks.length; j++) {
          final a = bucketTracks[i];
          final b = bucketTracks[j];
          if (a.song.id == b.song.id) continue;
          final da = a.analysis.durationMs ?? a.song.durationMs;
          final db = b.analysis.durationMs ?? b.song.durationMs;
          if (da == null || db == null) continue;
          if ((da - db).abs() > durationToleranceMs) continue;
          final ba = a.analysis.bitrateKbps;
          final bb = b.analysis.bitrateKbps;
          if (ba == null || bb == null || ba != bb) continue;
          union(a.song.id, b.song.id, DuplicateMatchStrategy.durationBitrate);
        }
      }
    }

    // Tier 4: metadata key
    final byMeta = <String, List<AnalyzedTrack>>{};
    for (final t in tracks) {
      final key = _metadataKey(t);
      if (key == null) continue;
      byMeta.putIfAbsent(key, () => []).add(t);
    }
    for (final group in byMeta.values) {
      if (group.length < 2) continue;
      for (var i = 1; i < group.length; i++) {
        union(group.first.song.id, group[i].song.id, DuplicateMatchStrategy.metadata);
      }
    }

    final byRoot = <String, List<AnalyzedTrack>>{};
    for (final t in tracks) {
      final root = find(t.song.id);
      byRoot.putIfAbsent(root, () => []).add(t);
    }

    final now = DateTime.now().toUtc();
    final groups = <DuplicateGroup>[];
    for (final entry in byRoot.entries) {
      final members = entry.value;
      if (members.length < 2) continue;
      final keep = _quality.recommendKeep(members);
      final strategy =
          strategyOf[entry.key] ?? DuplicateMatchStrategy.metadata;
      groups.add(
        DuplicateGroup(
          id: _uuid.v4(),
          matchStrategy: strategy,
          recommendedSongId: keep.song.id,
          members: [
            for (final m in members)
              DuplicateGroupMember(
                songId: m.song.id,
                qualityScore: _quality.score(m),
                isRecommended: m.song.id == keep.song.id,
              ),
          ],
          createdAt: now,
        ),
      );
    }
    return groups;
  }

  int _rank(DuplicateMatchStrategy s) => switch (s) {
        DuplicateMatchStrategy.audioHash => 4,
        DuplicateMatchStrategy.fingerprint => 3,
        DuplicateMatchStrategy.durationBitrate => 2,
        DuplicateMatchStrategy.metadata => 1,
      };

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
