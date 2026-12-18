import 'package:app/core/errors/app_failure.dart';
import 'package:app/core/logging/app_logger.dart';
import 'package:app/db/app_database.dart';
import 'package:app/domain/entities/acoustic_fingerprint.dart';
import 'package:app/domain/entities/album.dart';
import 'package:app/domain/entities/artist.dart';
import 'package:app/domain/entities/song.dart';
import 'package:app/domain/repositories/i_music_library_repository.dart';
import 'package:app/domain/repositories/indexed_media_paths.dart';
import 'package:drift/drift.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: IMusicLibraryRepository)
class DriftMusicLibraryRepository
    implements IMusicLibraryRepository, IndexedMediaPaths {
  DriftMusicLibraryRepository(this._db, this._logger);

  final AppDatabase _db;
  final AppLogger _logger;

  @override
  AppTask<Song> upsertSong(Song song) {
    return TaskEither.tryCatch(() async {
      await _db
          .into(_db.songRecords)
          .insertOnConflictUpdate(_toCompanion(song));
      _logger.debug('Song upserted: ${song.id}');
      return song;
    }, _mapError);
  }

  @override
  AppTask<Song> getSongById(String id) {
    return TaskEither.tryCatch(() async {
      final row = await (_db.select(
        _db.songRecords,
      )..where((t) => t.id.equals(id))).getSingleOrNull();
      if (row == null) {
        throw NotFoundFailure('Song not found: $id');
      }
      return _toDomain(row);
    }, _mapError);
  }

  @override
  AppTask<Song?> findSongByFilePath(String filePath) {
    return TaskEither.tryCatch(() async {
      final row = await (_db.select(
        _db.songRecords,
      )..where((t) => t.filePath.equals(filePath))).getSingleOrNull();
      return row == null ? null : _toDomain(row);
    }, _mapError);
  }

  @override
  AppTask<List<String>> indexedPathsAfter(String? path, {int limit = 200}) {
    return TaskEither.tryCatch(() async {
      final rows = await _db
          .customSelect(
            path == null
                ? 'SELECT file_path FROM song_records ORDER BY file_path LIMIT ?'
                : 'SELECT file_path FROM song_records WHERE file_path > ? ORDER BY file_path LIMIT ?',
            variables: [
              if (path != null) Variable<String>(path),
              Variable<int>(limit),
            ],
            readsFrom: {_db.songRecords},
          )
          .get();
      return rows
          .map((row) => row.read<String>('file_path'))
          .toList(growable: false);
    }, _mapError);
  }

  @override
  AppTask<List<Song>> listSongs({int limit = 100, int offset = 0}) {
    return TaskEither.tryCatch(() async {
      final rows =
          await (_db.select(_db.songRecords)
                ..orderBy([(t) => OrderingTerm.asc(t.title)])
                ..limit(limit, offset: offset))
              .get();
      return rows.map(_toDomain).toList(growable: false);
    }, _mapError);
  }

  @override
  AppTask<List<Song>> searchSongs({
    String query = '',
    String? genre,
    int? year,
    int limit = 100,
    int offset = 0,
  }) {
    return TaskEither.tryCatch(() async {
      final normalized = query.trim();
      final escaped = normalized
          .replaceAll('\\', '\\\\')
          .replaceAll('%', '\\%')
          .replaceAll('_', '\\_');
      final pattern = '%$escaped%';
      final statement = _db.select(_db.songRecords)
        ..where((t) {
          final textMatch = normalized.isEmpty
              ? const Constant(true)
              : t.title.like(pattern, escapeChar: '\\') |
                    t.artistName.like(pattern, escapeChar: '\\') |
                    t.albumTitle.like(pattern, escapeChar: '\\') |
                    t.filePath.like(pattern, escapeChar: '\\');
          final genreMatch = genre == null || genre.isEmpty
              ? const Constant(true)
              : t.genre.equals(genre);
          final yearMatch = year == null
              ? const Constant(true)
              : t.year.equals(year);
          return textMatch & genreMatch & yearMatch;
        })
        ..orderBy([
          (t) => OrderingTerm.asc(t.title),
          (t) => OrderingTerm.asc(t.id),
        ])
        ..limit(limit, offset: offset);
      final rows = await statement.get();
      return rows.map(_toDomain).toList(growable: false);
    }, _mapError);
  }

  @override
  Stream<List<Song>> watchSongs({int limit = 500}) {
    return (_db.select(_db.songRecords)
          ..orderBy([(t) => OrderingTerm.asc(t.title)])
          ..limit(limit))
        .watch()
        .map((rows) => rows.map(_toDomain).toList(growable: false));
  }

  @override
  AppTask<Album> upsertAlbum(Album album) => TaskEither.left(
    const UnimplementedFailure('Albums persistence is Phase 4+'),
  );

  @override
  AppTask<Album> getAlbumById(String id) => TaskEither.left(
    const UnimplementedFailure('Albums persistence is Phase 4+'),
  );

  @override
  AppTask<List<Album>> listAlbums({int limit = 100, int offset = 0}) =>
      TaskEither.left(
        const UnimplementedFailure('Albums persistence is Phase 4+'),
      );

  @override
  AppTask<Artist> upsertArtist(Artist artist) => TaskEither.left(
    const UnimplementedFailure('Artists persistence is Phase 4+'),
  );

  @override
  AppTask<Artist> getArtistById(String id) => TaskEither.left(
    const UnimplementedFailure('Artists persistence is Phase 4+'),
  );

  @override
  AppTask<List<Artist>> listArtists({int limit = 100, int offset = 0}) =>
      TaskEither.left(
        const UnimplementedFailure('Artists persistence is Phase 4+'),
      );

  @override
  AppTask<AcousticFingerprint> upsertFingerprint(
    AcousticFingerprint fingerprint,
  ) => TaskEither.left(
    const UnimplementedFailure('Fingerprint persistence is Phase 4+'),
  );

  @override
  AppTask<AcousticFingerprint?> findFingerprintBySongId(String songId) =>
      TaskEither.left(
        const UnimplementedFailure('Fingerprint persistence is Phase 4+'),
      );

  SongRecordsCompanion _toCompanion(Song song) {
    return SongRecordsCompanion.insert(
      id: song.id,
      filePath: song.filePath,
      title: song.title,
      albumId: Value(song.albumId),
      artistId: Value(song.artistId),
      artistName: Value(song.artistName),
      albumTitle: Value(song.albumTitle),
      trackNumber: Value(song.trackNumber),
      discNumber: Value(song.discNumber),
      durationMs: Value(song.durationMs),
      year: Value(song.year),
      genre: Value(song.genre),
      acousticFingerprintId: Value(song.acousticFingerprintId),
      lastScannedAt: Value(song.lastScannedAt),
    );
  }

  Song _toDomain(SongRecord row) {
    return Song(
      id: row.id,
      filePath: row.filePath,
      title: row.title,
      albumId: row.albumId,
      artistId: row.artistId,
      artistName: row.artistName,
      albumTitle: row.albumTitle,
      trackNumber: row.trackNumber,
      discNumber: row.discNumber,
      durationMs: row.durationMs,
      year: row.year,
      genre: row.genre,
      acousticFingerprintId: row.acousticFingerprintId,
      lastScannedAt: row.lastScannedAt,
    );
  }

  AppFailure _mapError(Object error, StackTrace stackTrace) {
    if (error is AppFailure) {
      return error;
    }
    return InfrastructureFailure(
      'Music library persistence failed',
      cause: error,
    );
  }
}
