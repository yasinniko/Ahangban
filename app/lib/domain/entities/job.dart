import 'package:freezed_annotation/freezed_annotation.dart';

part 'job.freezed.dart';

enum JobType {
  libraryScan,
  metadataEnrichment,
  fingerprintGeneration,
  artworkFetch,
  tagWrite,

  /// Day-1 audio parse/fingerprint probe via flutter_rust_bridge.
  audioParse,

  /// Move/rename files into Artist/Album structure.
  fileOrganize,

  /// Reverses a prior physical write/move using stored before/after payload.
  undo,

  /// Deep Rust integrity scan (payload hash + corruption) for one file.
  audioIntegrityScan,

  /// Batch duplicate detection over analyzed library tracks.
  duplicateDetection,

  /// Prepare Unknown/ routing preview for unidentified tracks.
  unknownRouting,

  /// Quarantine (soft-delete) a file into `.musesync-trash/`.
  fileQuarantine,

  /// Resolve one duplicate group by quarantining non-kept members.
  duplicateResolve,
}

enum JobStatus { pending, running, paused, completed, failed, cancelled }

@freezed
abstract class Job with _$Job {
  const Job._();

  const factory Job({
    required String id,
    required JobType type,
    required JobStatus status,
    @Default(0.0) double progress,
    required DateTime createdAt,
    DateTime? updatedAt,
    DateTime? startedAt,
    DateTime? completedAt,
    String? errorMessage,
    @Default(<String, String>{}) Map<String, String> payload,
  }) = _Job;

  // A physical mutation cannot safely be replayed or rolled back at an
  // arbitrary await. Once claimed, it must finish or enter manual recovery.
  bool get hasPhysicalSideEffects => const {
    JobType.undo,
    JobType.fileQuarantine,
    JobType.fileOrganize,
    JobType.tagWrite,
    JobType.duplicateResolve,
  }.contains(type);

  bool get canPause => status == JobStatus.running && !hasPhysicalSideEffects;
  bool get canResume => status == JobStatus.paused;
  bool get canCancel =>
      status == JobStatus.pending ||
      (status == JobStatus.running && !hasPhysicalSideEffects) ||
      status == JobStatus.paused;
  bool get isTerminal =>
      status == JobStatus.completed ||
      status == JobStatus.failed ||
      status == JobStatus.cancelled;
}
