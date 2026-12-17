import 'package:app/core/errors/app_failure.dart';
import 'package:app/core/logging/app_logger.dart';
import 'package:app/data/plugins/metadata_plugin_registry.dart';
import 'package:app/domain/dtos/metadata_candidate.dart';
import 'package:app/domain/dtos/metadata_search_query.dart';
import 'package:app/domain/entities/job.dart';
import 'package:app/domain/repositories/i_job_queue_repository.dart';
import 'package:app/domain/repositories/i_music_library_repository.dart';
import 'package:app/domain/services/metadata_cleaning_service.dart';
import 'package:app/domain/services/metadata_enrichment_policy.dart';
import 'package:app/domain/services/metadata_match_scorer.dart';
import 'package:app/src/rust/api/audio_parser.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'package:uuid/uuid.dart';

typedef FingerprintFn =
    Future<AcousticFingerprintResult> Function({required String path});

/// Orchestrates fingerprinting + provider search + match policy.
@injectable
class EnrichMetadataUseCase {
  EnrichMetadataUseCase(
    this._library,
    this._plugins,
    this._jobQueue,
    this._logger,
    this._cleaner,
  ) : _fingerprintFn = generateAcousticFingerprint,
      _policy = MetadataEnrichmentPolicy();

  EnrichMetadataUseCase.forTesting(
    this._library,
    this._plugins,
    this._jobQueue,
    this._logger,
    this._fingerprintFn, {
    MetadataCleaningService? cleaner,
    MetadataEnrichmentPolicy? policy,
  }) : _cleaner = cleaner ?? MetadataCleaningService(),
       _policy = policy ?? MetadataEnrichmentPolicy();

  final IMusicLibraryRepository _library;
  final MetadataPluginRegistry _plugins;
  final IJobQueueRepository _jobQueue;
  final AppLogger _logger;
  final FingerprintFn _fingerprintFn;
  final MetadataCleaningService _cleaner;
  final MetadataEnrichmentPolicy _policy;
  final Uuid _uuid = const Uuid();

  /// Enrich a single song: fingerprint locally, query enabled plugins, decide.
  AppTask<MatchDecision> call(String songId) {
    return TaskEither(() async {
      try {
        final songResult = await _library.getSongById(songId).run();
        final song = songResult.match((f) => throw f, (s) => s);

        AcousticFingerprintResult? fp;
        try {
          fp = await _fingerprintFn(path: song.filePath);
        } catch (error) {
          _logger.error(
            'Fingerprint failed for ${song.filePath}',
            error: error,
          );
        }

        // Clean query information for online lookup without touching original DB tag
        final queryInfo = _cleaner.buildQueryInfo(
          filePath: song.filePath,
          rawTitle: song.title,
          rawArtist: song.artistName,
        );

        final query = MetadataSearchQuery(
          title: queryInfo.cleanedTitle ?? song.title,
          artistName: queryInfo.cleanedArtist,
          filePath: song.filePath,
          // The bundled chromaprint_lite is not AcoustID compatible.
          // Keep metadata search available without submitting a pseudo-fingerprint.
          fingerprint: fp?.algorithm == 'chromaprint' ? fp?.fingerprint : null,
          durationSecs: fp?.algorithm == 'chromaprint'
              ? fp?.durationSecs.round()
              : null,
        );

        final candidates = <MetadataCandidate>[];
        for (final plugin in _plugins.enabled) {
          if (plugin.id == 'acoustid' &&
              (query.fingerprint == null || query.durationSecs == null)) {
            continue;
          }
          final result = await plugin.searchMetadata(query).run();
          result.match(
            (failure) => _logger.error(
              'Plugin ${plugin.id} search failed',
              error: failure,
            ),
            candidates.addAll,
          );
        }

        final decisionResult = _policy.evaluate(
          local: song,
          candidates: candidates,
          fingerprintScore: _bestAcoustIdScore(candidates),
        );

        final decision = decisionResult.match((f) => throw f, (d) => d);

        if (decision.action == MatchAction.autoRepair) {
          final job = Job(
            id: _uuid.v4(),
            type: JobType.tagWrite,
            status: JobStatus.pending,
            createdAt: DateTime.now().toUtc(),
            payload: {
              'songId': song.id,
              'filePath': song.filePath,
              'title': decision.candidate.title ?? song.title,
              'artistName': decision.candidate.artistName ?? '',
              'albumTitle': decision.candidate.albumTitle ?? '',
              'score': '${decision.score}',
              'source': decision.candidate.providerId,
            },
          );
          final enqueued = await _jobQueue.enqueue(job).run();
          enqueued.match(
            (f) => throw f,
            (_) => _logger.debug(
              'Auto-repair job queued for ${song.id} (score=${decision.score})',
            ),
          );
        }

        return Right(decision);
      } catch (error) {
        if (error is AppFailure) {
          return Left(error);
        }
        return Left(
          InfrastructureFailure('Metadata enrichment failed', cause: error),
        );
      }
    });
  }

  double? _bestAcoustIdScore(List<MetadataCandidate> candidates) {
    double? best;
    for (final c in candidates) {
      if (c.providerId != 'acoustid') {
        continue;
      }
      if (best == null || c.confidence.value > best) {
        best = c.confidence.value;
      }
    }
    return best;
  }
}
