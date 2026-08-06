import 'dart:io';

import 'package:archive/archive.dart';
import 'package:app/core/errors/app_failure.dart';
import 'package:app/core/logging/app_logger.dart';
import 'package:app/domain/entities/log_entry.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'package:path/path.dart' as p;

/// Zips buffered [AppLogger] entries (and optional extras) to a local file.
@injectable
class ExportLogsUseCase {
  ExportLogsUseCase(this._logger);

  final AppLogger _logger;

  AppTask<String> call({
    required String destinationZipPath,
    List<LogEntry>? entries,
  }) {
    return TaskEither(() async {
      try {
        final dest = destinationZipPath.trim();
        if (dest.isEmpty) {
          return const Left(
            ValidationFailure('Export destination path is empty'),
          );
        }

        final lines = (entries ?? _logger.recentEntries(limit: 2000))
            .map((e) => e.toExportLine())
            .join('\n');

        final archive = Archive()
          ..addFile(
            ArchiveFile(
              'musesync-logs.txt',
              lines.length,
              lines.codeUnits,
            ),
          );

        final bytes = ZipEncoder().encode(archive);
        if (bytes.isEmpty) {
          return const Left(
            InfrastructureFailure('Failed to encode log archive'),
          );
        }

        final file = File(dest);
        await file.parent.create(recursive: true);
        await file.writeAsBytes(bytes, flush: true);

        _logger.performance('Logs exported to $dest');
        return Right(dest);
      } catch (error) {
        if (error is AppFailure) {
          return Left(error);
        }
        return Left(
          InfrastructureFailure('Log export failed', cause: error),
        );
      }
    });
  }

  static String suggestPath(String directory) {
    final stamp = DateTime.now()
        .toUtc()
        .toIso8601String()
        .replaceAll(':', '-')
        .split('.')
        .first;
    return p.join(directory, 'musesync-logs-$stamp.zip');
  }
}
