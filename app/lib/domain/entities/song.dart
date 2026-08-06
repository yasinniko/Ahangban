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
    /// Display / tag artist name (optional; may be unresolved from library ids).
    String? artistName,
    /// Display / tag album title.
    String? albumTitle,
    int? trackNumber,
    int? discNumber,
    int? durationMs,
    int? year,
    String? genre,
    String? acousticFingerprintId,
    DateTime? lastScannedAt,
  }) = _Song;
}
