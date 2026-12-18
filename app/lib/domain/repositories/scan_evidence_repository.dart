import 'dart:io';

import 'package:app/core/errors/app_failure.dart';

/// File evidence collected at parse time. A missing record always requires a
/// fresh parse, including for libraries created before incremental scanning.
/// Equal stat values cannot detect edits that preserve size and timestamps.
/// Non-MP3 tag sidecars are not included in this stamp. Sidecar-only edits
/// require clearing the stored evidence before reindexing.
class ScanFileStamp {
  const ScanFileStamp(this.size, this.modifiedMicros, this.changedMicros);

  final int size;
  final int modifiedMicros;
  final int changedMicros;

  static Future<ScanFileStamp?> read(String path) async {
    final stat = await File(path).stat();
    if (stat.type != FileSystemEntityType.file) return null;
    return ScanFileStamp(
      stat.size,
      stat.modified.microsecondsSinceEpoch,
      stat.changed.microsecondsSinceEpoch,
    );
  }

  bool matches(ScanFileStamp other) =>
      size == other.size &&
      modifiedMicros == other.modifiedMicros &&
      changedMicros == other.changedMicros;
}

/// Optional capability for repositories that persist successful parse evidence.
abstract interface class ScanEvidenceRepository {
  AppTask<ScanFileStamp?> readScanEvidence(String path);
  AppTask<void> clearScanEvidence(String path);
  AppTask<void> writeScanEvidence(
    String path,
    String songId,
    ScanFileStamp stamp,
  );
}
