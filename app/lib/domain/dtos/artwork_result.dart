import 'package:freezed_annotation/freezed_annotation.dart';

part 'artwork_result.freezed.dart';

@freezed
abstract class ArtworkResult with _$ArtworkResult {
  const factory ArtworkResult({
    required String providerId,
    required String imageUrl,
    String? localCachePath,
    int? width,
    int? height,
  }) = _ArtworkResult;
}
