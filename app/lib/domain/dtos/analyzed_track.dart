import 'package:app/domain/entities/audio_analysis.dart';
import 'package:app/domain/entities/song.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'analyzed_track.freezed.dart';

/// Song + deep analysis inputs for duplicate / quality engines.
@freezed
abstract class AnalyzedTrack with _$AnalyzedTrack {
  const AnalyzedTrack._();

  const factory AnalyzedTrack({
    required Song song,
    required AudioAnalysis analysis,
    String? artistName,
    String? albumTitle,
  }) = _AnalyzedTrack;

  String get title => song.title;
  String? get effectiveArtist => artistName ?? song.artistName;
  String? get effectiveAlbum => albumTitle ?? song.albumTitle;
}
