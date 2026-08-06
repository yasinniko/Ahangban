import '../../core/errors/app_failure.dart';
import '../dtos/tag_write_request.dart';
import '../entities/song.dart';

/// Abstract contract for reading/writing local media tags and moving files.
///
/// Implementations must use atomic write/replace strategies.
abstract class ITagEditorRepository {
  AppTask<Song> readTags(String filePath);

  /// Writes tags using an atomic temp-file then replace strategy.
  AppTask<Song> writeTags(TagWriteRequest request);

  /// Moves/renames a file atomically (creates parent dirs as needed).
  AppTask<String> moveFile({
    required String sourcePath,
    required String destinationPath,
  });
}
