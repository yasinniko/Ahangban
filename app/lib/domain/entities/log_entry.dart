/// Severity for buffered [AppLogger] lines shown in History & Logs.
enum LogSeverity { debug, error, performance }

/// One in-memory log line retained for the History viewer / export.
class LogEntry {
  const LogEntry({
    required this.timestamp,
    required this.severity,
    required this.message,
    this.error,
  });

  final DateTime timestamp;
  final LogSeverity severity;
  final String message;
  final String? error;

  String toExportLine() {
    final ts = timestamp.toUtc().toIso8601String();
    final err = error == null ? '' : ' | error=$error';
    return '[$ts] ${severity.name.toUpperCase()}: $message$err';
  }
}
