import 'dart:async';
import 'dart:collection';

import 'package:app/domain/entities/log_entry.dart';
import 'package:injectable/injectable.dart';
import 'package:logger/logger.dart';

abstract class AppLogger {
  void debug(String message, {Object? error, StackTrace? stackTrace});
  void error(String message, {Object? error, StackTrace? stackTrace});
  void performance(String message, {Duration? duration, Object? error});

  /// Newest-first snapshot of the in-memory ring buffer.
  List<LogEntry> recentEntries({int limit = 500});

  /// Live buffer updates for the History & Logs viewer.
  Stream<List<LogEntry>> watchEntries();
}

/// Base for tests / fakes — empty buffer helpers inherited via [extends].
abstract class AppLoggerBase implements AppLogger {
  @override
  List<LogEntry> recentEntries({int limit = 500}) => const [];

  @override
  Stream<List<LogEntry>> watchEntries() => const Stream.empty();
}

@LazySingleton(as: AppLogger)
class AppLoggerImpl implements AppLogger {
  AppLoggerImpl() : _logger = Logger();

  final Logger _logger;
  static const _capacity = 1000;
  final ListQueue<LogEntry> _buffer = ListQueue<LogEntry>();
  final _controller = StreamController<List<LogEntry>>.broadcast();

  @override
  void debug(String message, {Object? error, StackTrace? stackTrace}) {
    _logger.d(message, error: error, stackTrace: stackTrace);
    _record(LogSeverity.debug, message, error);
  }

  @override
  void error(String message, {Object? error, StackTrace? stackTrace}) {
    _logger.e(message, error: error, stackTrace: stackTrace);
    _record(LogSeverity.error, message, error);
  }

  @override
  void performance(String message, {Duration? duration, Object? error}) {
    final suffix = duration == null ? '' : ' (${duration.inMilliseconds}ms)';
    final full = '$message$suffix';
    _logger.i(full, error: error);
    _record(LogSeverity.performance, full, error);
  }

  @override
  List<LogEntry> recentEntries({int limit = 500}) {
    final all =
        _buffer.toList(growable: false).reversed.toList(growable: false);
    if (all.length <= limit) {
      return all;
    }
    return all.sublist(0, limit);
  }

  @override
  Stream<List<LogEntry>> watchEntries() async* {
    yield recentEntries();
    yield* _controller.stream;
  }

  void _record(LogSeverity severity, String message, Object? error) {
    final entry = LogEntry(
      timestamp: DateTime.now().toUtc(),
      severity: severity,
      message: message,
      error: error?.toString(),
    );
    _buffer.addLast(entry);
    while (_buffer.length > _capacity) {
      _buffer.removeFirst();
    }
    if (!_controller.isClosed) {
      _controller.add(recentEntries());
    }
  }
}
