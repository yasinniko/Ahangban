import 'dart:convert';

import 'package:freezed_annotation/freezed_annotation.dart';

part 'undo_payload.freezed.dart';

enum UndoOperation {
  tagWrite,
  rename,
  move,
}

/// Serializable undo snapshot stored in a Drift job payload.
@freezed
abstract class UndoPayload with _$UndoPayload {
  const UndoPayload._();

  const factory UndoPayload({
    required UndoOperation operation,
    required String songId,
    required String beforePath,
    required String afterPath,
    /// JSON map of previous tag fields (title/artist/...).
    @Default('{}') String beforeTagsJson,
    @Default('{}') String afterTagsJson,
  }) = _UndoPayload;

  Map<String, String> toJobPayload() => {
        'operation': operation.name,
        'songId': songId,
        'beforePath': beforePath,
        'afterPath': afterPath,
        'beforeTagsJson': beforeTagsJson,
        'afterTagsJson': afterTagsJson,
      };

  static UndoPayload? tryFromJobPayload(Map<String, String> payload) {
    final operationName = payload['operation'];
    final songId = payload['songId'];
    final beforePath = payload['beforePath'];
    final afterPath = payload['afterPath'];
    if (operationName == null ||
        songId == null ||
        beforePath == null ||
        afterPath == null) {
      return null;
    }
    final operation = UndoOperation.values.where((o) => o.name == operationName);
    if (operation.isEmpty) {
      return null;
    }
    return UndoPayload(
      operation: operation.first,
      songId: songId,
      beforePath: beforePath,
      afterPath: afterPath,
      beforeTagsJson: payload['beforeTagsJson'] ?? '{}',
      afterTagsJson: payload['afterTagsJson'] ?? '{}',
    );
  }

  static String tagsToJson(Map<String, String?> tags) => jsonEncode(
        tags.map((k, v) => MapEntry(k, v ?? '')),
      );
}
