import 'package:freezed_annotation/freezed_annotation.dart';

part 'album.freezed.dart';

@freezed
abstract class Album with _$Album {
  const factory Album({
    required String id,
    required String title,
    String? artistId,
    int? year,
    String? albumArtist,
    String? musicBrainzId,
    String? coverArtPath,
  }) = _Album;
}
