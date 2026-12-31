enum ImportState { scanning, processing, paused, completed, cancelled, failed }

class ImportSession {
  const ImportSession({
    required this.id,
    required this.rootPath,
    required this.state,
    required this.scanComplete,
    required this.total,
    required this.discovered,
    required this.queued,
    required this.processed,
    required this.skipped,
    required this.failed,
    required this.cancelled,
    required this.scanErrors,
    this.errorMessage,
  });

  final String id, rootPath;
  final ImportState state;
  final bool scanComplete;
  final int total,
      discovered,
      queued,
      processed,
      skipped,
      failed,
      cancelled,
      scanErrors;
  final String? errorMessage;

  bool get active =>
      state == ImportState.scanning || state == ImportState.processing;
  bool get canResume => state == ImportState.paused;
  bool get canCancel => active || canResume;
  int get finished => processed + failed + cancelled;
}
