import 'package:app/core/logging/app_logger.dart';
import 'package:app/data/library/drift_music_library_repository.dart';
import 'package:app/db/app_database.dart';
import 'package:app/domain/entities/song.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

class _SilentLogger extends AppLoggerBase {
  @override
  void debug(String message, {Object? error, StackTrace? stackTrace}) {}
  @override
  void error(String message, {Object? error, StackTrace? stackTrace}) {}
  @override
  void performance(String message, {Duration? duration, Object? error}) {}
}

void main() {
  test(
    'search filters, escapes wildcards and pages synthetic library',
    () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final repo = DriftMusicLibraryRepository(db, _SilentLogger());
      await db.transaction(() async {
        for (var i = 0; i < 1500; i++) {
          final result = await repo
              .upsertSong(
                Song(
                  id: '$i',
                  filePath: '/music/$i.mp3',
                  title: 'Track %_ ${i.toString().padLeft(4, '0')}',
                  genre: i.isEven ? 'Jazz' : 'Rock',
                  year: i % 3 == 0 ? 2020 : 2021,
                ),
              )
              .run();
          expect(result.isRight(), isTrue);
        }
      });
      final timer = Stopwatch()..start();
      final first =
          (await repo
                  .searchSongs(
                    query: '%_',
                    genre: 'Jazz',
                    year: 2020,
                    limit: 80,
                  )
                  .run())
              .getOrElse((_) => throw StateError('search failed'));
      final second =
          (await repo
                  .searchSongs(
                    query: '%_',
                    genre: 'Jazz',
                    year: 2020,
                    limit: 80,
                    offset: 80,
                  )
                  .run())
              .getOrElse((_) => throw StateError('search failed'));
      timer.stop();
      print(
        'Two filtered pages over 1500 songs: ${timer.elapsedMilliseconds}ms',
      );
      expect(first, hasLength(80));
      expect(second, hasLength(80));
      expect(first.every((s) => s.genre == 'Jazz' && s.year == 2020), isTrue);
      expect(
        first
            .map((s) => s.id)
            .toSet()
            .intersection(second.map((s) => s.id).toSet()),
        isEmpty,
      );
      final absent = await repo.searchSongs(query: '%missing_').run();
      expect(
        absent.getOrElse((_) => throw StateError('search failed')),
        isEmpty,
      );
    },
  );

  test('database failure is returned as a failure', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    final repo = DriftMusicLibraryRepository(db, _SilentLogger());
    addTearDown(db.close);
    await db.customStatement('DROP TABLE ${db.songRecords.actualTableName}');
    expect((await repo.searchSongs(query: 'test').run()).isLeft(), isTrue);
  });
}
