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
    @Default(20) int limit,
  }) = _MetadataSearchQuery;
}
