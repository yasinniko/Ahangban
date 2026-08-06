import 'package:app/domain/dtos/tag_write_request.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'preview_result.freezed.dart';

/// One proposed change in a dry-run or apply plan.
@freezed
abstract class FileChangePreview with _$FileChangePreview {
  const FileChangePreview._();

  const factory FileChangePreview({
    required String songId,
    required String currentPath,
    required String proposedPath,
    TagWriteRequest? tagChanges,
  }) = _FileChangePreview;

  bool get pathChanged => currentPath != proposedPath;
  bool get tagsChanged => tagChanges != null;
  bool get willRenameOrMove => pathChanged;
  bool get willChange => pathChanged || tagsChanged;
}

/// Detailed preview of tag writes, renames, and folder moves.
@freezed
abstract class PreviewResult with _$PreviewResult {
  const factory PreviewResult({
    required List<FileChangePreview> changes,
    @Default(true) bool isDryRun,
  }) = _PreviewResult;
}
