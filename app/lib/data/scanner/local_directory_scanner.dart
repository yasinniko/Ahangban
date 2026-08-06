import 'dart:io';

import 'package:app/core/errors/app_failure.dart';
import 'package:app/core/logging/app_logger.dart';
import 'package:app/data/scanner/supported_audio_formats.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

/// Recursively streams audio files from a directory tree.
///
/// Uses [Directory.list] so paths are yielded incrementally — never loads the
/// full tree into memory.
@lazySingleton
class LocalDirectoryScanner {
  LocalDirectoryScanner(this._logger);

  final AppLogger _logger;

  /// Yields matching audio [File]s under [rootPath] as they are discovered.
  Stream<File> scan(String rootPath) async* {
    final root = Directory(rootPath);
    if (!await root.exists()) {
      throw NotFoundFailure('Scan root does not exist: $rootPath');
    }

    final stopwatch = Stopwatch()..start();
    var emitted = 0;

    await for (final entity in root.list(
      recursive: true,
      followLinks: false,
    )) {
      if (entity is! File) {
        continue;
      }
      if (!SupportedAudioFormats.isSupported(entity.path)) {
        continue;
      }
      emitted++;
      yield entity;
    }

    stopwatch.stop();
    _logger.performance(
      'Directory scan completed ($emitted audio files)',
      duration: stopwatch.elapsed,
    );
  }

  /// Convenience wrapper that maps scan stream failures into [AppTask].
  AppTask<Stream<File>> openScan(String rootPath) {
    return TaskEither.tryCatch(
      () async {
        // Validate root eagerly; stream itself remains lazy.
        final root = Directory(rootPath);
        if (!await root.exists()) {
          throw NotFoundFailure('Scan root does not exist: $rootPath');
        }
        return scan(rootPath);
      },
      (error, _) {
        if (error is AppFailure) {
          return error;
        }
        if (error is PathAccessException || error is FileSystemException) {
          return InfrastructureFailure(
            'Permission or IO error while opening scan root: $rootPath',
            cause: error,
          );
        }
        return InfrastructureFailure(
          'Failed to open directory scanner',
          cause: error,
        );
      },
    );
  }
}
