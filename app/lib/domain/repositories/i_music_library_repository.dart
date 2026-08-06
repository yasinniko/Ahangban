import '../../core/errors/app_failure.dart';
import '../entities/acoustic_fingerprint.dart';
import '../entities/album.dart';
import '../entities/artist.dart';
import '../entities/song.dart';

/// Abstract contract for offline-first music library persistence/querying.
abstract class IMusicLibraryRepository {
  AppTask<Song> upsertSong(Song song);
  AppTask<Song> getSongById(String id);
  AppTask<Song?> findSongByFilePath(String filePath);
  AppTask<List<Song>> listSongs({int limit = 100, int offset = 0});

  /// Live song list updates for UI (bounded for memory safety).
  Stream<List<Song>> watchSongs({int limit = 500});

  AppTask<Album> upsertAlbum(Album album);
  AppTask<Album> getAlbumById(String id);
  AppTask<List<Album>> listAlbums({int limit = 100, int offset = 0});

  AppTask<Artist> upsertArtist(Artist artist);
  AppTask<Artist> getArtistById(String id);
  AppTask<List<Artist>> listArtists({int limit = 100, int offset = 0});

  AppTask<AcousticFingerprint> upsertFingerprint(AcousticFingerprint fingerprint);
  AppTask<AcousticFingerprint?> findFingerprintBySongId(String songId);
}
