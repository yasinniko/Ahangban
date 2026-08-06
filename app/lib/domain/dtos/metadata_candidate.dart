import 'package:freezed_annotation/freezed_annotation.dart';

import '../value_objects/confidence_score.dart';

part 'metadata_candidate.freezed.dart';

/// Provider-neutral metadata candidate used at the plugin boundary.
@freezed
abstract class MetadataCandidate with _$MetadataCandidate {
  const factory MetadataCandidate({
    required String providerId,
    String? title,
    String? artistName,
    String? albumTitle,
    int? year,
    int? trackNumber,
    String? genre,
    String? artworkUrl,
    String? externalId,
    required ConfidenceScore confidence,
  }) = _MetadataCandidate;
}
