import 'package:app/core/errors/app_failure.dart';
import 'package:app/domain/dtos/preview_result.dart';
import 'package:app/domain/entities/song.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'package:path/path.dart' as p;

/// Identifies untagged / unidentified tracks and prepares `Unknown/` moves.
///
/// Dry-run only — returns a [PreviewResult] without touching the filesystem.
@injectable
class RouteUnknownSongsUseCase {
  RouteUnknownSongsUseCase();

  AppResult<PreviewResult> call({
    required List<Song> songs,
    required String libraryRoot,
    Set<String> identifiedSongIds = const {},
  }) {
    if (libraryRoot.trim().isEmpty) {
      return const Left(ValidationFailure('libraryRoot cannot be empty'));
    }

    final changes = <FileChangePreview>[];
    for (final song in songs) {
      if (!_isUnknown(song, identifiedSongIds)) {
        continue;
      }
      final fileName = p.basename(song.filePath);
      final proposed = p.join(libraryRoot, 'Unknown', fileName);
      if (proposed == song.filePath) {
        continue;
      }
      changes.add(
        FileChangePreview(
          songId: song.id,
          currentPath: song.filePath,
          proposedPath: proposed,
        ),
      );
    }

    return Right(PreviewResult(changes: changes, isDryRun: true));
  }

  bool _isUnknown(Song song, Set<String> identifiedSongIds) {
    if (identifiedSongIds.contains(song.id)) {
      return false;
    }
    if (song.acousticFingerprintId != null &&
        song.acousticFingerprintId!.isNotEmpty) {
      return false;
    }
    final title = song.title.trim().toLowerCase();
    final artist = (song.artistName ?? '').trim().toLowerCase();
    final base = p.basenameWithoutExtension(song.filePath).toLowerCase();
    final looksUntitled =
        title.isEmpty || title == 'unknown title' || title == base;
    final looksNoArtist =
        artist.isEmpty || artist == 'unknown artist' || artist == 'unknown';
    return looksUntitled && looksNoArtist;
  }
}
