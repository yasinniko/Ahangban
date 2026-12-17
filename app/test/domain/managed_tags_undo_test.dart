import 'package:app/application/execute_undo_use_case.dart';
import 'package:app/core/errors/app_failure.dart';
import 'package:app/domain/dtos/managed_tags.dart';
import 'package:app/domain/dtos/tag_write_request.dart';
import 'package:app/domain/dtos/undo_payload.dart';
import 'package:app/domain/entities/song.dart';
import 'package:app/domain/repositories/i_tag_editor_repository.dart';
import 'package:fpdart/fpdart.dart';
import 'package:flutter_test/flutter_test.dart';

class _Editor implements ITagEditorRepository, ManagedTagRepository {
  _Editor(this.tags);
  ManagedTags tags;
  int moves = 0;
  int restores = 0;

  @override
  AppTask<ManagedTags> readManagedTags(String path) => TaskEither.right(tags);

  @override
  AppTask<Song> restoreManagedTags({
    required String songId,
    required String filePath,
    required ManagedTags tags,
  }) {
    restores++;
    this.tags = tags;
    return TaskEither.right(
      Song(id: songId, filePath: filePath, title: tags.title ?? 'fallback'),
    );
  }

  @override
  AppTask<String> moveFile({
    required String sourcePath,
    required String destinationPath,
  }) {
    moves++;
    return TaskEither.right(destinationPath);
  }

  @override
  AppTask<Song> readTags(String path) => throw UnimplementedError();

  @override
  AppTask<Song> writeTags(TagWriteRequest request) =>
      throw UnimplementedError();
}

void main() {
  test('versioned snapshots distinguish empty and absent fields', () {
    const tags = ManagedTags(title: '', artistName: null, genre: '');
    final decoded = ManagedTags.tryFromJson(tags.toJson())!;
    expect(decoded.title, '');
    expect(decoded.artistName, isNull);
    expect(decoded.genre, '');
    final legacy = ManagedTags.tryFromJson(
      '{"title":"Old","artistName":"","albumTitle":"","year":"","trackNumber":"","genre":""}',
    )!;
    expect(legacy.title, 'Old');
    expect(legacy.artistName, isNull);
  });

  test('undo refuses external changes before moving', () async {
    const before = ManagedTags(title: 'Old');
    const after = ManagedTags(title: 'New', genre: 'Rock');
    final editor = _Editor(const ManagedTags(title: 'External'));
    final result = await ExecuteUndoUseCase(editor)(
      UndoPayload(
        operation: UndoOperation.move,
        songId: 'song',
        beforePath: 'before.mp3',
        afterPath: 'after.mp3',
        beforeTagsJson: before.toJson(),
        afterTagsJson: after.toJson(),
      ),
    ).run();
    expect(result.isLeft(), isTrue);
    expect(editor.moves, 0);
    expect(editor.restores, 0);
  });

  test(
    'versioned undo rejects missing post-operation snapshot before moving',
    () async {
      const before = ManagedTags(title: 'Old');
      final editor = _Editor(const ManagedTags(title: 'New'));
      final result = await ExecuteUndoUseCase(editor)(
        UndoPayload(
          operation: UndoOperation.move,
          songId: 'song',
          beforePath: 'before.mp3',
          afterPath: 'after.mp3',
          beforeTagsJson: before.toJson(),
          afterTagsJson: '{}',
        ),
      ).run();
      expect(result.isLeft(), isTrue);
      expect(editor.moves, 0);
      expect(editor.restores, 0);
    },
  );

  test(
    'undo restores absent managed fields after a matching snapshot',
    () async {
      const before = ManagedTags(title: 'Old');
      const after = ManagedTags(title: 'New', genre: 'Rock');
      final editor = _Editor(after);
      final result = await ExecuteUndoUseCase(editor)(
        UndoPayload(
          operation: UndoOperation.move,
          songId: 'song',
          beforePath: 'before.mp3',
          afterPath: 'after.mp3',
          beforeTagsJson: before.toJson(),
          afterTagsJson: after.toJson(),
        ),
      ).run();
      expect(result.isRight(), isTrue);
      expect(editor.moves, 1);
      expect(editor.restores, 1);
      expect(editor.tags.genre, isNull);
    },
  );
}
