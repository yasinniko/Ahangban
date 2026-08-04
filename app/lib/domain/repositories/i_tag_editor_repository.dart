import '../../core/errors/app_failure.dart';
import '../dtos/tag_write_request.dart';
import '../entities/song.dart';

/// Abstract contract for reading/writing local media tags.
///
/// Implementations (e.g. Rust bridge adapters) live in the data layer.
abstract class ITagEditorRepository {
  AppTask<Song> readTags(String filePath);

  AppTask<Song> writeTags(TagWriteRequest request);
}
