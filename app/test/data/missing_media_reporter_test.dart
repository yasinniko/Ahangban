import 'dart:io';

import 'package:app/core/logging/app_logger.dart';
import 'package:app/data/library/drift_music_library_repository.dart';
import 'package:app/data/scanner/missing_media_reporter.dart';
import 'package:app/db/app_database.dart';
import 'package:app/domain/entities/song.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

class _Logger extends AppLoggerBase {
  @override
  void debug(String message, {Object? error, StackTrace? stackTrace}) {}
  @override
  void error(String message, {Object? error, StackTrace? stackTrace}) {}
  @override
  void performance(String message, {Duration? duration, Object? error}) {}
}

void main() {
  test('reports only absent paths in the selected available root', () async {
    final temp = await Directory.systemTemp.createTemp('missing-media-');
    final root = await Directory(p.join(temp.path, 'root')).create();
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(() async {
      await db.close();
      await temp.delete(recursive: true);
    });
    final library = DriftMusicLibraryRepository(db, _Logger());
    final missing = p.join(root.path, 'nested', 'missing.mp3');
    final present = p.join(root.path, 'present.mp3');
    final blocked = p.join(root.path, 'not-a-directory', 'hidden.mp3');
    await File(present).writeAsString('audio');
    await File(p.join(root.path, 'not-a-directory')).writeAsString('file');
    final paths = [
      missing,
      present,
      p.join(root.path, 'PRESENT.MP3'),
      blocked,
      p.join(temp.path, 'other.mp3'),
      p.join(root.path, 'notes.txt'),
    ];
    for (final path in paths) {
      final result = await library
          .upsertSong(Song(id: path, filePath: path, title: path))
          .run();
      result.match((f) => throw StateError(f.message), (_) {});
    }
    // Link creation may require privileges on Windows.
    final link = Link(p.join(root.path, 'linked'));
    try {
      await link.create(temp.path);
      final linkedPath = p.join(link.path, 'unobserved.mp3');
      final result = await library
          .upsertSong(
            Song(id: linkedPath, filePath: linkedPath, title: linkedPath),
          )
          .run();
      result.match((f) => throw StateError(f.message), (_) {});
    } on FileSystemException {
      // The case and unavailable-root checks still run without link privileges.
    }
    final firstPage = (await library.indexedPathsAfter(null, limit: 2).run())
        .getOrElse((f) => throw StateError(f.message));
    final nextPage = (await library.indexedPathsAfter(firstPage.last, limit: 2).run())
        .getOrElse((f) => throw StateError(f.message));
    expect(nextPage, hasLength(2));
    expect(nextPage.any(firstPage.contains), isFalse);
    final reporter = MissingMediaReporter();
    final report = await reporter.report(root.path, library);
    expect(report!.count, 1);
    expect(report.paths, [missing]);
    expect(
      await reporter.report(p.join(temp.path, 'unavailable'), library),
      isNull,
    );
    expect(
      await reporter.report(root.path, library, isCancelled: () => true),
      isNull,
    );
    await File(missing).create(recursive: true);
    final restored = await reporter.report(root.path, library);
    expect(restored!.count, 0);
    final retained = await library.findSongByFilePath(missing).run();
    expect(retained.getOrElse((f) => throw StateError(f.message)), isNotNull);
  });
}
