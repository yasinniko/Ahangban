import 'dart:convert';

import 'package:app/core/errors/app_failure.dart';
import 'package:app/domain/dtos/tag_write_request.dart';
import 'package:app/domain/dtos/undo_payload.dart';
import 'package:app/domain/repositories/i_tag_editor_repository.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

/// Reverts a prior physical write/move using an [UndoPayload] snapshot.
@injectable
class ExecuteUndoUseCase {
  ExecuteUndoUseCase(this._tagEditor);

  final ITagEditorRepository _tagEditor;

  AppTask<Unit> call(UndoPayload payload) {
    return TaskEither(() async {
      // Restore path first when needed (file currently at afterPath).
      if (payload.beforePath != payload.afterPath) {
        final move = await _tagEditor
            .moveFile(
              sourcePath: payload.afterPath,
              destinationPath: payload.beforePath,
            )
            .run();
        final moveFailure = move.fold((f) => f, (_) => null);
        if (moveFailure != null) {
          return Left(moveFailure);
        }
      }

      if (payload.operation == UndoOperation.tagWrite ||
          payload.beforeTagsJson != '{}' &&
              payload.beforeTagsJson != payload.afterTagsJson) {
        final tags = _tagsFromJson(payload.beforeTagsJson);
        if (tags.isNotEmpty) {
          final write = await _tagEditor
              .writeTags(
                TagWriteRequest(
                  songId: payload.songId,
                  filePath: payload.beforePath,
                  title: tags['title'],
                  artistName: tags['artistName'],
                  albumTitle: tags['albumTitle'],
                  year: int.tryParse(tags['year'] ?? ''),
                  trackNumber: int.tryParse(tags['trackNumber'] ?? ''),
                  genre: tags['genre'],
                ),
              )
              .run();
          final writeFailure = write.fold((f) => f, (_) => null);
          if (writeFailure != null) {
            return Left(writeFailure);
          }
        }
      }

      return const Right(unit);
    });
  }

  Map<String, String> _tagsFromJson(String json) {
    try {
      final decoded = jsonDecode(json);
      if (decoded is! Map) {
        return const {};
      }
      return decoded.map(
        (key, value) => MapEntry(key.toString(), value?.toString() ?? ''),
      );
    } on FormatException {
      return const {};
    }
  }
}
