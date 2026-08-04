import 'package:injectable/injectable.dart';
import 'package:logger/logger.dart';

abstract class AppLogger {
  void debug(String message, {Object? error, StackTrace? stackTrace});
  void error(String message, {Object? error, StackTrace? stackTrace});
  void performance(String message, {Duration? duration, Object? error});
}

@LazySingleton(as: AppLogger)
class AppLoggerImpl implements AppLogger {
  final Logger _logger;

  AppLoggerImpl() : _logger = Logger();

  @override
  void debug(String message, {Object? error, StackTrace? stackTrace}) {
    _logger.d(message, error: error, stackTrace: stackTrace);
  }

  @override
  void error(String message, {Object? error, StackTrace? stackTrace}) {
    _logger.e(message, error: error, stackTrace: stackTrace);
  }

  @override
  void performance(String message,
      {Duration? duration, Object? error}) {
    final suffix = duration == null ? '' : ' (${duration.inMilliseconds}ms)';
    _logger.i('$message$suffix', error: error);
  }
}

