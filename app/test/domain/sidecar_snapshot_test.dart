import 'dart:io';
import 'package:app/core/logging/app_logger.dart';
import 'package:app/data/tags/rust_tag_editor_repository.dart';
import 'package:app/src/rust/api/tag_editor.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('sidecar snapshots restore original bytes and absence', () async {
    final dir = await Directory.systemTemp.createTemp('ahangban-sidecar-test');
    try {
      final path = '${dir.path}/track.flac';
      final sidecar = File('$path.musesync.tags.json');
      final editor = RustTagEditorRepository.forTesting(
        AppLoggerImpl(),
        readTags: ({required String path}) async =>
            const AudioTags(title: 'Title'),
        writeTags: ({required String path, required AudioTags tags}) async =>
            path,
        moveFile:
            ({
              required String sourcePath,
              required String destinationPath,
            }) async => destinationPath,
      );
      final absent = (await editor.readManagedTags(path).run()).getOrElse(
        (f) => throw f,
      );
      await sidecar.writeAsString('{"title":"Title","extra":"preserve"}');
      final original = (await editor.readManagedTags(path).run()).getOrElse(
        (f) => throw f,
      );
      await sidecar.writeAsString('changed');
      expect(
        (await editor
                .restoreManagedTags(songId: 's', filePath: path, tags: original)
                .run())
            .isRight(),
        isTrue,
      );
      expect(
        await sidecar.readAsString(),
        '{"title":"Title","extra":"preserve"}',
      );
      expect(
        (await editor
                .restoreManagedTags(songId: 's', filePath: path, tags: absent)
                .run())
            .isRight(),
        isTrue,
      );
      expect(await sidecar.exists(), isFalse);
    } finally {
      await dir.delete(recursive: true);
    }
  });
}
