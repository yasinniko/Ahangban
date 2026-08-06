import 'package:app/core/errors/app_failure.dart';
import 'package:app/core/logging/app_logger.dart';
import 'package:app/domain/dtos/analyzed_track.dart';
import 'package:app/domain/entities/duplicate_group.dart';
import 'package:app/domain/repositories/i_integrity_repository.dart';
import 'package:app/domain/repositories/i_music_library_repository.dart';
import 'package:app/domain/services/duplicate_detection_engine.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

/// Loads analyses + songs, runs the tiered duplicate engine, persists groups.
@injectable
class DetectDuplicatesUseCase {
  DetectDuplicatesUseCase(
    this._library,
    this._integrity,
    this._logger,
  ) : _engine = DuplicateDetectionEngine();

  DetectDuplicatesUseCase.forTesting(
    this._library,
    this._integrity,
    this._logger, {
    DuplicateDetectionEngine? engine,
  }) : _engine = engine ?? DuplicateDetectionEngine();

  final IMusicLibraryRepository _library;
  final IIntegrityRepository _integrity;
  final AppLogger _logger;
  final DuplicateDetectionEngine _engine;

  AppTask<List<DuplicateGroup>> call({
    int songLimit = 2000,
    bool replaceExisting = true,
  }) {
    return TaskEither(() async {
      final stopwatch = Stopwatch()..start();

      final songsResult =
          await _library.listSongs(limit: songLimit, offset: 0).run();
      final songs = songsResult.match(
        (failure) => throw failure,
        (value) => value,
      );

      final analysesResult =
          await _integrity.listAnalyses(limit: songLimit).run();
      final analyses = analysesResult.match(
        (failure) => throw failure,
        (value) => value,
      );
      final analysisBySong = {
        for (final a in analyses) a.songId: a,
      };

      final tracks = <AnalyzedTrack>[];
      for (final song in songs) {
        final analysis = analysisBySong[song.id];
        if (analysis == null || analysis.isCorrupted) {
          continue;
        }
        tracks.add(
          AnalyzedTrack(
            song: song,
            analysis: analysis,
            artistName: song.artistName,
            albumTitle: song.albumTitle,
          ),
        );
      }

      final groups = _engine.detect(tracks);

      if (replaceExisting) {
        final cleared = await _integrity.clearDuplicateGroups().run();
        final clearFailure = cleared.fold((f) => f, (_) => null);
        if (clearFailure != null) {
          return Left(clearFailure);
        }
      }

      for (final group in groups) {
        final saved = await _integrity.upsertDuplicateGroup(group).run();
        final failure = saved.fold((f) => f, (_) => null);
        if (failure != null) {
          return Left(failure);
        }
      }

      stopwatch.stop();
      _logger.performance(
        'Duplicate detection: ${groups.length} group(s) from ${tracks.length} tracks',
        duration: stopwatch.elapsed,
      );
      return Right(groups);
    });
  }
}
