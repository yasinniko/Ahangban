import 'package:app/application/organization_destination_check.dart';
import 'package:app/core/errors/app_failure.dart';
import 'package:app/domain/dtos/preview_result.dart';
import 'package:app/domain/dtos/song_naming_context.dart';
import 'package:app/domain/dtos/tag_write_request.dart';
import 'package:app/domain/entities/song.dart';
import 'package:app/domain/services/folder_organization_engine.dart';
import 'package:app/domain/services/rename_template_engine.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'package:path/path.dart' as p;

/// Builds a dry-run [PreviewResult] without modifying the filesystem.
@injectable
class PreviewOrganizationUseCase {
  PreviewOrganizationUseCase() : _renameEngine = const RenameTemplateEngine();

  PreviewOrganizationUseCase.forTesting({RenameTemplateEngine? renameEngine})
    : _renameEngine = renameEngine ?? const RenameTemplateEngine();

  final RenameTemplateEngine _renameEngine;

  AppResult<PreviewResult> call({
    required List<Song> songs,
    required String libraryRoot,
    String fileNameTemplate = '%track% - %title%',
    String? renameOnlyTemplate,
    Map<String, TagWriteRequest>? pendingTagWrites,
  }) {
    if (songs.isEmpty) {
      return const Right(PreviewResult(changes: [], isDryRun: true));
    }

    final folderEngine = FolderOrganizationEngine(
      fileNameTemplate: fileNameTemplate,
      renameEngine: _renameEngine,
    );

    final changes = <FileChangePreview>[];
    for (final song in songs) {
      final ext = p.extension(song.filePath);
      final context = SongNamingContext(
        song: song,
        artistName: song.artistName,
        albumTitle: song.albumTitle,
        extension: ext,
      );

      final AppResult<String> pathResult;
      if (renameOnlyTemplate != null) {
        pathResult = _renameEngine
            .render(template: renameOnlyTemplate, context: context)
            .map((name) => p.join(p.dirname(song.filePath), name));
      } else {
        pathResult = folderEngine.buildDestinationPath(
          libraryRoot: libraryRoot,
          context: context,
        );
      }

      final failureOrPath = pathResult.fold<Object>(
        (failure) => failure,
        (path) => path,
      );
      if (failureOrPath is AppFailure) {
        return Left(failureOrPath);
      }

      changes.add(
        FileChangePreview(
          songId: song.id,
          currentPath: song.filePath,
          proposedPath: failureOrPath as String,
          tagChanges: pendingTagWrites?[song.id],
        ),
      );
    }

    final conflict = checkOrganizationDestinations(changes);
    if (conflict != null) return Left(conflict);

    return Right(PreviewResult(changes: changes, isDryRun: true));
  }
}
