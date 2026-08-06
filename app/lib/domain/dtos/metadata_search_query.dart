import 'package:freezed_annotation/freezed_annotation.dart';

part 'metadata_search_query.freezed.dart';

@freezed
abstract class MetadataSearchQuery with _$MetadataSearchQuery {
  const factory MetadataSearchQuery({
    String? title,
    String? artistName,
    String? albumTitle,
    String? acoustId,
    String? filePath,
    /// Chromaprint fingerprint string (never the audio bytes).
    String? fingerprint,
    /// Track duration in whole seconds (AcoustID).
    int? durationSecs,
    @Default(20) int limit,
  }) = _MetadataSearchQuery;
}
