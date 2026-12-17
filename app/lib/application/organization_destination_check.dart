import 'dart:io';

import 'package:app/core/errors/app_failure.dart';
import 'package:app/domain/dtos/preview_result.dart';
import 'package:path/path.dart' as p;

/// A preflight check. The native move also refuses to replace a destination
/// because the filesystem can change after this check.
AppFailure? checkOrganizationDestinations(List<FileChangePreview> changes) {
  final destinations = <String>{};
  try {
    for (final change in changes.where((change) => change.willRenameOrMove)) {
      final destination = p.normalize(p.absolute(change.proposedPath));
      final key = Platform.isWindows ? destination.toLowerCase() : destination;
      if (!destinations.add(key)) {
        return ConflictFailure(
          'Multiple files target the same path: $destination',
        );
      }
      if (FileSystemEntity.typeSync(destination, followLinks: false) !=
          FileSystemEntityType.notFound) {
        return ConflictFailure('Destination already exists: $destination');
      }
    }
    return null;
  } on FileSystemException catch (error) {
    return InfrastructureFailure(
      'Could not inspect destination paths',
      cause: error,
    );
  }
}
