import 'package:freezed_annotation/freezed_annotation.dart';

part 'tag_write_request.freezed.dart';

/// Domain request for writing tags to a media file (no I/O here).
@freezed
abstract class TagWriteRequest with _$TagWriteRequest {
  const factory TagWriteRequest({
    required String songId,
    required String filePath,
    String? title,
    String? artistName,
    String? albumTitle,
    int? year,
    int? trackNumber,
    String? genre,
  }) = _TagWriteRequest;
}
