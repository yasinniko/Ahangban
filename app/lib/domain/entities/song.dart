import 'package:freezed_annotation/freezed_annotation.dart';

part 'song.freezed.dart';

@freezed
abstract class Song with _$Song {
  const factory Song({
    required String id,
    required String filePath,
    required String title,
    String? albumId,
    String? artistId,
    int? trackNumber,
    int? discNumber,
    int? durationMs,
    int? year,
    String? genre,
    String? acousticFingerprintId,
    DateTime? lastScannedAt,
  }) = _Song;
}
