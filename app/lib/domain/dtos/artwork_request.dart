import 'package:freezed_annotation/freezed_annotation.dart';

part 'artwork_request.freezed.dart';

@freezed
abstract class ArtworkRequest with _$ArtworkRequest {
  const factory ArtworkRequest({
    String? songId,
    String? albumTitle,
    String? artistName,
    String? artworkUrl,
  }) = _ArtworkRequest;
}
