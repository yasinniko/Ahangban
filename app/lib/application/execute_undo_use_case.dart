import 'dart:convert';

import 'package:app/core/errors/app_failure.dart';
import 'package:app/domain/dtos/managed_tags.dart';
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
      final needsTags =
          payload.beforeTagsJson != payload.afterTagsJson &&
          payload.beforeTagsJson != '{}';
      final snapshot = needsTags
          ? ManagedTags.tryFromJson(payload.beforeTagsJson)
          : null;
      if (ManagedTags.isCurrentSnapshot(payload.beforeTagsJson) &&
          (ManagedTags.tryFromJson(payload.beforeTagsJson) == null ||
              !ManagedTags.isCurrentSnapshot(payload.afterTagsJson) ||
              ManagedTags.tryFromJson(payload.afterTagsJson) == null)) {
        return const Left(
          ValidationFailure('Invalid versioned undo snapshots'),
        );
      }
      Map<String, dynamic>? legacyPatch;
      if (needsTags && snapshot == null) {
        try {
          final decoded = jsonDecode(payload.beforeTagsJson);
          const fields = {
            'title',
            'artistName',
            'albumTitle',
            'year',
            'trackNumber',
            'genre',
          };
          if (decoded is! Map<String, dynamic> ||
              decoded.isEmpty ||
              !decoded.keys.every(fields.contains) ||
              !decoded.values.every(
                (v) => v == null || v is String || v is num,
              )) {
            return const Left(ValidationFailure('Invalid undo tag snapshot'));
          }
          legacyPatch = decoded;
        } on FormatException {
          return const Left(ValidationFailure('Invalid undo tag snapshot'));
        }
      }
      final editor = _tagEditor;
      if (snapshot != null && editor is! ManagedTagRepository) {
        return const Left(
          UnimplementedFailure('Exact tag restoration is unavailable'),
        );
      }

      if (snapshot != null &&
          ManagedTags.isCurrentSnapshot(payload.afterTagsJson)) {
        final expected = ManagedTags.tryFromJson(payload.afterTagsJson);
        if (expected == null) {
          return const Left(
            ValidationFailure('Invalid undo post-operation snapshot'),
          );
        }
        final current = await editor.readTagSnapshot(payload.afterPath).run();
        final failure = current.fold((f) => f, (_) => null);
        if (failure != null) return Left(failure);
        final actual = current.fold((_) => null, (tags) => tags);
        if (actual!.toJson() != expected.toJson()) {
          return const Left(
            ConflictFailure('File tags changed since this operation'),
          );
        }
      }

      if (payload.beforePath != payload.afterPath) {
        final move = await editor
            .moveFile(
              sourcePath: payload.afterPath,
              destinationPath: payload.beforePath,
            )
            .run();
        final failure = move.fold((f) => f, (_) => null);
        if (failure != null) return Left(failure);
      }

      if (snapshot != null) {
        final write = await (editor as ManagedTagRepository)
            .restoreManagedTags(
              songId: payload.songId,
              filePath: payload.beforePath,
              tags: snapshot,
            )
            .run();
        final failure = write.fold((f) => f, (_) => null);
        if (failure != null) return Left(failure);
      } else if (legacyPatch != null) {
        String? text(String key) => legacyPatch![key]?.toString();
        final write = await editor
            .writeTags(
              TagWriteRequest(
                songId: payload.songId,
                filePath: payload.beforePath,
                title: text('title'),
                artistName: text('artistName'),
                albumTitle: text('albumTitle'),
                year: int.tryParse(text('year') ?? ''),
                trackNumber: int.tryParse(text('trackNumber') ?? ''),
                genre: text('genre'),
              ),
            )
            .run();
        final failure = write.fold((f) => f, (_) => null);
        if (failure != null) return Left(failure);
      }
      return const Right(unit);
    });
  }
}
