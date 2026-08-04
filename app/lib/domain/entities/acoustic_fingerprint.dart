import 'package:freezed_annotation/freezed_annotation.dart';

part 'acoustic_fingerprint.freezed.dart';

@freezed
abstract class AcousticFingerprint with _$AcousticFingerprint {
  const factory AcousticFingerprint({
    required String id,
    required String songId,
    required String fingerprint,
    required int durationMs,
    String? acoustId,
    DateTime? createdAt,
  }) = _AcousticFingerprint;
}
