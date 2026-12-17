import 'package:app/core/errors/app_failure.dart';
import 'package:app/domain/dtos/analyzed_track.dart';
import 'package:app/domain/entities/audio_analysis.dart';
import 'package:app/domain/entities/duplicate_group.dart';
import 'package:app/domain/entities/song.dart';
import 'package:app/domain/services/duplicate_detection_engine.dart';
import 'package:app/domain/services/duplicate_quality_resolver.dart';
import 'package:app/application/route_unknown_songs_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

AnalyzedTrack _track({
  required String id,
  required String path,
  String title = 'Song',
  String? artist = 'Artist',
  String? album = 'Album',
  String? hash,
  String? fingerprint,
  int? bitrate = 320,
  int? durationMs = 180000,
  bool lossless = false,
  bool corrupted = false,
  int? year = 2020,
  int? trackNumber = 1,
  String? genre = 'Rock',
}) {
  return AnalyzedTrack(
    song: Song(
      id: id,
      filePath: path,
      title: title,
      artistName: artist,
      albumTitle: album,
      year: year,
      trackNumber: trackNumber,
      genre: genre,
      durationMs: durationMs,
    ),
    analysis: AudioAnalysis(
      songId: id,
      audioPayloadSha256: hash,
      acousticFingerprint: fingerprint,
      durationMs: durationMs,
      bitrateKbps: bitrate,
      format: lossless ? 'flac' : 'mp3',
      isLossless: lossless,
      isCorrupted: corrupted,
      analyzedAt: DateTime.utc(2026, 8, 7),
    ),
    artistName: artist,
    albumTitle: album,
  );
}

void main() {
  group('DuplicateQualityResolver', () {
    const resolver = DuplicateQualityResolver();

    test('prefers lossless over high-bitrate lossy', () {
      final lossy = _track(
        id: 'a',
        path: r'C:\a.mp3',
        bitrate: 320,
        lossless: false,
      );
      final lossless = _track(
        id: 'b',
        path: r'C:\b.flac',
        bitrate: 1000,
        lossless: true,
      );
      expect(resolver.score(lossless), greaterThan(resolver.score(lossy)));
      expect(resolver.recommendKeep([lossy, lossless]).song.id, 'b');
    });

    test('penalizes corrupted files', () {
      final good = _track(id: 'a', path: r'C:\a.mp3');
      final bad = _track(id: 'b', path: r'C:\b.mp3', corrupted: true);
      expect(resolver.score(good), greaterThan(resolver.score(bad)));
    });
  });

  group('DuplicateDetectionEngine', () {
    test('groups by identical audio payload hash', () {
      final engine = DuplicateDetectionEngine();
      final groups = engine.detect([
        _track(id: '1', path: r'C:\a.mp3', hash: 'abc'),
        _track(id: '2', path: r'C:\b.mp3', hash: 'abc', bitrate: 128),
        _track(id: '3', path: r'C:\c.mp3', hash: 'zzz'),
      ]);
      expect(groups, hasLength(1));
      expect(groups.first.matchStrategy, DuplicateMatchStrategy.audioHash);
      expect(
        groups.first.members.map((m) => m.songId),
        containsAll(['1', '2']),
      );
      expect(groups.first.recommendedSongId, isNotNull);
    });

    test('fingerprint and duration edges cannot expand an exact group', () {
      final groups = DuplicateDetectionEngine().detect([
        _track(id: 'a', path: 'a.wav', hash: 'same', fingerprint: 'f1'),
        _track(id: 'b', path: 'b.wav', hash: 'same', fingerprint: 'f2'),
        _track(id: 'c', path: 'c.wav', hash: 'different', fingerprint: 'f2'),
      ]);

      expect(groups, hasLength(1));
      expect(groups.single.matchStrategy, DuplicateMatchStrategy.audioHash);
      expect(groups.single.members.map((member) => member.songId), ['a', 'b']);
    });

    test('duration groups stay within the full tolerance span', () {
      final groups = DuplicateDetectionEngine().detect([
        _track(id: 'a', path: 'a.wav', durationMs: 10000),
        _track(id: 'b', path: 'b.wav', durationMs: 11500),
        _track(id: 'c', path: 'c.wav', durationMs: 13000),
      ]);

      expect(groups, hasLength(1));
      expect(
        groups.single.matchStrategy,
        DuplicateMatchStrategy.durationBitrate,
      );
      expect(groups.single.members.map((member) => member.songId), ['a', 'b']);
    });

    test('groups by fingerprint when hashes differ', () {
      final engine = DuplicateDetectionEngine();
      final groups = engine.detect([
        _track(id: '1', path: r'C:\a.mp3', hash: 'h1', fingerprint: 'fp'),
        _track(id: '2', path: r'C:\b.mp3', hash: 'h2', fingerprint: 'fp'),
      ]);
      expect(groups, hasLength(1));
      expect(groups.first.matchStrategy, DuplicateMatchStrategy.fingerprint);
    });
  });

  group('RouteUnknownSongsUseCase', () {
    test('routes untagged tracks to Unknown/ preserving filename', () {
      final useCase = RouteUnknownSongsUseCase();
      final result = useCase(
        libraryRoot: 'Music',
        songs: [
          Song(
            id: 'u1',
            filePath: p.join('Music', 'inbox', 'track01.mp3'),
            title: 'track01',
          ),
          Song(
            id: 'k1',
            filePath: p.join('Music', 'known.mp3'),
            title: 'Known',
            artistName: 'Someone',
          ),
        ],
      );
      expect(result.isRight(), isTrue);
      final preview = result.getOrElse((l) => throw StateError(l.message));
      expect(preview.isDryRun, isTrue);
      expect(preview.changes, hasLength(1));
      expect(preview.changes.first.proposedPath, contains(r'Unknown'));
      expect(
        preview.changes.first.proposedPath.endsWith('track01.mp3'),
        isTrue,
      );
    });

    test('rejects empty library root', () {
      final useCase = RouteUnknownSongsUseCase();
      final result = useCase(libraryRoot: '', songs: const []);
      expect(result.isLeft(), isTrue);
      expect(result.fold((f) => f, (_) => null), isA<ValidationFailure>());
    });
  });

  group('CorruptionFailure', () {
    test('is an AppFailure subtype', () {
      const failure = CorruptionFailure('broken_mpeg_frame_sync');
      expect(failure, isA<AppFailure>());
      expect(failure.message, 'broken_mpeg_frame_sync');
    });
  });
}
