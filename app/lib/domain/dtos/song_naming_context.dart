import 'package:app/domain/entities/song.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'song_naming_context.freezed.dart';

/// Inputs for template rename / folder organization (pure domain).
@freezed
abstract class SongNamingContext with _$SongNamingContext {
  const factory SongNamingContext({
    required Song song,
    String? artistName,
    String? albumTitle,
    /// Including leading dot, e.g. `.mp3`.
    @Default('') String extension,
  }) = _SongNamingContext;
}
