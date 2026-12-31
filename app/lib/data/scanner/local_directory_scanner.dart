import 'dart:io';

import 'package:app/core/errors/app_failure.dart';
import 'package:app/core/logging/app_logger.dart';
import 'package:app/data/scanner/supported_audio_formats.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

/// Either a regular file or an inaccessible subtree. Links are not traversed.
class Discovery {
  const Discovery.file(this.path, this.supported) : error = null;
  const Discovery.issue(this.path, this.error) : supported = false;
  final String path;
  final bool supported;
  final String? error;
}

@lazySingleton
class LocalDirectoryScanner {
  LocalDirectoryScanner(this._logger);

  final AppLogger _logger;

  /// One directory at a time; O(depth) traversal stack, no file list.
  /// A root failure is fatal; an unreadable descendant becomes a diagnostic,
  /// and traversal continues with its siblings.
  Stream<Discovery> discover(String rootPath) async* {
    final root = Directory(rootPath);
    if (!await root.exists()) {
      throw const NotFoundFailure(
        'Scan root does not exist or is inaccessible',
      );
    }
    yield* _walk(root, root: true);
  }

  Stream<Discovery> _walk(Directory directory, {bool root = false}) async* {
    try {
      await for (final entity in directory.list(followLinks: false)) {
        if (entity is Directory) {
          yield* _walk(entity);
        } else if (entity is File) {
          yield Discovery.file(
            entity.path,
            SupportedAudioFormats.isSupported(entity.path),
          );
        }
      }
    } on FileSystemException {
      if (root) rethrow;
      yield Discovery.issue(directory.path, 'Subfolder unreadable or removed');
    }
  }

  Stream<File> scan(String rootPath) async* {
    final stopwatch = Stopwatch()..start();
    var count = 0;
    await for (final entry in discover(rootPath)) {
      if (entry.supported) {
        count++;
        yield File(entry.path);
      }
    }
    _logger.performance(
      'Directory scan completed ($count audio files)',
      duration: stopwatch.elapsed,
    );
  }

  AppTask<Stream<File>> openScan(String rootPath) => TaskEither.tryCatch(
    () async {
      if (!await Directory(rootPath).exists()) {
        throw const NotFoundFailure('Scan root does not exist');
      }
      return scan(rootPath);
    },
    (error, _) => error is AppFailure
        ? error
        : InfrastructureFailure(
            'Failed to open directory scanner',
            cause: error,
          ),
  );
}
