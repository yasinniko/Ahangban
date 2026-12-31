import 'package:app/application/resolve_duplicates_use_case.dart';
import 'package:app/core/errors/app_failure.dart';
import 'package:app/core/logging/app_logger.dart';
import 'package:app/domain/entities/acoustic_fingerprint.dart';
import 'package:app/domain/entities/album.dart';
import 'package:app/domain/entities/artist.dart';
import 'package:app/domain/entities/audio_analysis.dart';
import 'package:app/domain/entities/corrupted_file_log.dart';
import 'package:app/domain/entities/duplicate_group.dart';
import 'package:app/domain/entities/job.dart';
import 'package:app/domain/entities/song.dart';
import 'package:app/domain/repositories/i_integrity_repository.dart';
import 'package:app/domain/repositories/i_job_queue_repository.dart';
import 'package:app/domain/repositories/i_music_library_repository.dart';
import 'package:app/presentation/providers/integrity_providers.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';

class _SilentLogger extends AppLoggerBase {
  @override
  void debug(String message, {Object? error, StackTrace? stackTrace}) {}

  @override
  void error(String message, {Object? error, StackTrace? stackTrace}) {}

  @override
  void performance(String message, {Duration? duration, Object? error}) {}
}

class _FakeJobs implements IJobQueueRepository {
  final List<Job> jobs = [];

  @override
  AppTask<Job> enqueue(Job job) {
    jobs.add(job);
    return TaskEither.right(job);
  }

  @override
  AppTask<Job> getById(String jobId) => TaskEither.left(NotFoundFailure(jobId));

  @override
  AppTask<List<Job>> listJobs({
    JobStatus? status,
    int limit = 100,
    int offset = 0,
  }) => TaskEither.right(jobs);

  @override
  Stream<List<Job>> watchJobs({JobStatus? status}) => Stream.value(jobs);

  @override
  AppTask<Job> pause(String jobId) => getById(jobId);

  @override
  AppTask<Job> resume(String jobId) => getById(jobId);

  @override
  AppTask<Job> cancel(String jobId) => getById(jobId);

  @override
  AppTask<JobRun?> claim(String jobId) => TaskEither.right(null);
  @override
  AppTask<bool> checkpoint(JobRun run) => TaskEither.right(false);
  @override
  AppTask<Job> complete(JobRun run, {Future<void> Function()? commit}) =>
      getById(run.job.id);
  @override
  AppTask<Job> fail(JobRun run, String errorMessage) => getById(run.job.id);
  @override
  AppTask<void> release(JobRun run) => TaskEither.right(null);
  @override
  AppTask<int> recoverInterruptedJobs() => TaskEither.right(0);
  @override
  AppTask<List<Job>> listRunnableJobs({String? sessionId, int limit = 32}) =>
      listJobs(status: JobStatus.pending, limit: limit);
}

class _FakeLibrary implements IMusicLibraryRepository {
  _FakeLibrary(this.songs);

  final Map<String, Song> songs;

  AppTask<Never> get _stub =>
      TaskEither.left(const UnimplementedFailure('n/a'));

  @override
  AppTask<Song> getSongById(String id) {
    final song = songs[id];
    if (song == null) {
      return TaskEither.left(NotFoundFailure(id));
    }
    return TaskEither.right(song);
  }

  @override
  AppTask<Song> upsertSong(Song song) => TaskEither.right(song);

  @override
  AppTask<Song?> findSongByFilePath(String filePath) => TaskEither.right(null);

  @override
  AppTask<List<Song>> listSongs({int limit = 100, int offset = 0}) =>
      TaskEither.right(songs.values.toList());

  @override
  Stream<List<Song>> watchSongs({int limit = 500}) =>
      Stream.value(songs.values.toList());

  @override
  AppTask<Album> upsertAlbum(Album album) => _stub;

  @override
  AppTask<Album> getAlbumById(String id) => _stub;

  @override
  AppTask<List<Album>> listAlbums({int limit = 100, int offset = 0}) => _stub;

  @override
  AppTask<Artist> upsertArtist(Artist artist) => _stub;

  @override
  AppTask<Artist> getArtistById(String id) => _stub;

  @override
  AppTask<List<Artist>> listArtists({int limit = 100, int offset = 0}) => _stub;

  @override
  AppTask<AcousticFingerprint> upsertFingerprint(
    AcousticFingerprint fingerprint,
  ) => _stub;

  @override
  AppTask<AcousticFingerprint?> findFingerprintBySongId(String songId) => _stub;
}

class _FakeIntegrity implements IIntegrityRepository {
  final removed = <String>[];

  AppTask<Never> get _stub =>
      TaskEither.left(const UnimplementedFailure('n/a'));

  @override
  AppTask<Unit> removeDuplicateGroup(String groupId) {
    removed.add(groupId);
    return TaskEither.right(unit);
  }

  @override
  AppTask<AudioAnalysis> upsertAnalysis(AudioAnalysis analysis) => _stub;

  @override
  AppTask<AudioAnalysis?> findAnalysisBySongId(String songId) => _stub;

  @override
  AppTask<List<AudioAnalysis>> listAnalyses({
    int limit = 500,
    int offset = 0,
  }) => _stub;

  @override
  AppTask<DuplicateGroup> upsertDuplicateGroup(DuplicateGroup group) => _stub;

  @override
  AppTask<List<DuplicateGroup>> listDuplicateGroups({int limit = 5000}) =>
      _stub;

  @override
  AppTask<Unit> clearDuplicateGroups() => TaskEither.right(unit);

  @override
  AppTask<DuplicateGroup> updateRecommendedKeep({
    required String groupId,
    required String keepSongId,
  }) => _stub;

  @override
  AppTask<CorruptedFileLog> logCorruption(CorruptedFileLog log) => _stub;

  @override
  AppTask<List<CorruptedFileLog>> listCorruptedFiles({
    int limit = 5000,
    bool includeIgnored = false,
  }) => _stub;

  @override
  AppTask<Unit> ignoreCorruptedFile(String id) => TaskEither.right(unit);

  @override
  AppTask<Unit> deleteCorruptedLog(String id) => TaskEither.right(unit);
}

void main() {
  group('ResolveDuplicatesUseCase', () {
    test('enqueues quarantine jobs for non-kept members', () async {
      final jobs = _FakeJobs();
      final integrity = _FakeIntegrity();
      final library = _FakeLibrary({
        'a': const Song(id: 'a', filePath: r'C:\a.mp3', title: 'A'),
        'b': const Song(id: 'b', filePath: r'C:\b.mp3', title: 'B'),
      });
      final useCase = ResolveDuplicatesUseCase(
        integrity,
        library,
        jobs,
        _SilentLogger(),
      );

      final group = DuplicateGroup(
        id: 'g1',
        matchStrategy: DuplicateMatchStrategy.audioHash,
        recommendedSongId: 'a',
        members: const [
          DuplicateGroupMember(
            songId: 'a',
            qualityScore: 10,
            isRecommended: true,
          ),
          DuplicateGroupMember(songId: 'b', qualityScore: 5),
        ],
        createdAt: DateTime.utc(2026, 8, 7),
      );

      final result = await useCase
          .resolveGroup(group: group, keepSongId: 'a')
          .run();
      expect(result.isRight(), isTrue);
      expect(result.getOrElse((l) => throw StateError(l.message)), 1);
      expect(jobs.jobs, hasLength(1));
      expect(jobs.jobs.first.type, JobType.fileQuarantine);
      expect(jobs.jobs.first.payload['sourcePath'], r'C:\b.mp3');
      expect(
        jobs.jobs.first.payload['destinationPath'],
        contains('.musesync-trash'),
      );
      expect(integrity.removed, ['g1']);
    });
  });

  group('IntegrityUiState keep overrides', () {
    test('DuplicateMemberView flags user keep distinctly from recommended', () {
      const member = DuplicateMemberView(
        songId: 'x',
        filePath: r'C:\x.mp3',
        title: 'X',
        qualityScore: 1,
        isRecommended: true,
        isUserKeep: false,
        bitrateKbps: 128,
        format: 'mp3',
      );
      expect(member.isRecommended, isTrue);
      expect(member.isUserKeep, isFalse);
    });
  });
}
