import 'package:app/core/errors/app_failure.dart';
import 'package:app/domain/dtos/song_naming_context.dart';
import 'package:app/domain/services/rename_template_engine.dart';
import 'package:fpdart/fpdart.dart';
import 'package:path/path.dart' as p;

/// Builds destination paths like `Artist/Album/Track.ext`.
class FolderOrganizationEngine {
  const FolderOrganizationEngine({
    this.fileNameTemplate = '%track% - %title%',
    RenameTemplateEngine? renameEngine,
  }) : _renameEngine = renameEngine ?? const RenameTemplateEngine();

  final String fileNameTemplate;
  final RenameTemplateEngine _renameEngine;

  /// Returns a destination path under [libraryRoot].
  AppResult<String> buildDestinationPath({
    required String libraryRoot,
    required SongNamingContext context,
  }) {
    if (libraryRoot.trim().isEmpty) {
      return const Left(ValidationFailure('libraryRoot cannot be empty'));
    }

    final bare = context.copyWith(extension: '');
    return _renameEngine.render(template: '%artist%', context: bare).flatMap(
      (artist) {
        return _renameEngine.render(template: '%album%', context: bare).flatMap(
          (album) {
            return _renameEngine
                .render(template: fileNameTemplate, context: context)
                .map(
                  (fileName) => p.join(libraryRoot, artist, album, fileName),
                );
          },
        );
      },
    );
  }
}
