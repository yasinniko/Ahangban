import 'package:freezed_annotation/freezed_annotation.dart';

part 'audio_analysis.freezed.dart';

/// Domain snapshot of a deep Rust audio inspection (payload hash + integrity).
@freezed
abstract class AudioAnalysis with _$AudioAnalysis {
  const factory AudioAnalysis({
    required String songId,
    String? audioPayloadSha256,
    String? acousticFingerprint,
    int? durationMs,
    int? bitrateKbps,
    String? format,
    @Default(false) bool isLossless,
    @Default(false) bool isCorrupted,
    @Default('') String corruptionReasons,
    required DateTime analyzedAt,
  }) = _AudioAnalysis;
}
