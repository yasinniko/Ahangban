import 'package:app/domain/entities/acoustic_fingerprint.dart';
import 'package:app/domain/entities/album.dart';
import 'package:app/domain/entities/artist.dart';
import 'package:app/domain/entities/job.dart';
import 'package:app/domain/entities/song.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Song', () {
    test('supports value equality via Freezed', () {
      const a = Song(
        id: 's1',
        filePath: '/music/a.mp3',
        title: 'Track',
        artistId: 'ar1',
      );
      const b = Song(
        id: 's1',
        filePath: '/music/a.mp3',
        title: 'Track',
        artistId: 'ar1',
      );
      expect(a, equals(b));
      expect(a.copyWith(title: 'Other').title, 'Other');
    });
  });

  group('Album / Artist / AcousticFingerprint', () {
    test('constructs with optional fields', () {
      const album = Album(id: 'al1', title: 'LP', year: 2020);
      const artist = Artist(id: 'ar1', name: 'Band');
      const fp = AcousticFingerprint(
        id: 'fp1',
        songId: 's1',
        fingerprint: 'abc',
        durationMs: 180000,
      );

      expect(album.title, 'LP');
      expect(artist.name, 'Band');
      expect(fp.fingerprint, 'abc');
    });
  });

  group('Job', () {
    final createdAt = DateTime.utc(2026, 8, 4);

    test('running job can be paused and cancelled', () {
      final job = Job(
        id: 'j1',
        type: JobType.libraryScan,
        status: JobStatus.running,
        createdAt: createdAt,
        progress: 0.4,
      );

      expect(job.canPause, isTrue);
      expect(job.canResume, isFalse);
      expect(job.canCancel, isTrue);
      expect(job.isTerminal, isFalse);
    });

    test('paused job can be resumed', () {
      final job = Job(
        id: 'j2',
        type: JobType.metadataEnrichment,
        status: JobStatus.paused,
        createdAt: createdAt,
      );

      expect(job.canResume, isTrue);
      expect(job.canPause, isFalse);
    });

    test('completed job is terminal and cannot be cancelled', () {
      final job = Job(
        id: 'j3',
        type: JobType.tagWrite,
        status: JobStatus.completed,
        createdAt: createdAt,
        progress: 1.0,
      );

      expect(job.isTerminal, isTrue);
      expect(job.canCancel, isFalse);
    });
  });
}
