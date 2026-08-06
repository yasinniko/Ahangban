import 'package:freezed_annotation/freezed_annotation.dart';

part 'duplicate_group.freezed.dart';

enum DuplicateMatchStrategy {
  /// Identical SHA-256 of audio payload (tags ignored).
  audioHash,
  /// Matching acoustic fingerprint.
  fingerprint,
  /// Close duration + bitrate (+ optional metadata).
  durationBitrate,
  /// Matching title/artist/album/track metadata.
  metadata,
}

@freezed
abstract class DuplicateGroupMember with _$DuplicateGroupMember {
  const factory DuplicateGroupMember({
    required String songId,
    required double qualityScore,
    @Default(false) bool isRecommended,
  }) = _DuplicateGroupMember;
}

@freezed
abstract class DuplicateGroup with _$DuplicateGroup {
  const factory DuplicateGroup({
    required String id,
    required DuplicateMatchStrategy matchStrategy,
    String? recommendedSongId,
    required List<DuplicateGroupMember> members,
    required DateTime createdAt,
    DateTime? updatedAt,
  }) = _DuplicateGroup;
}
