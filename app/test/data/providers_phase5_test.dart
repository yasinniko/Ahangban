import 'package:app/core/logging/app_logger.dart';
import 'package:app/data/network/api_rate_limiter.dart';
import 'package:app/data/network/provider_http_client.dart';
import 'package:app/data/network/provider_response_cache_store.dart';
import 'package:app/db/app_database.dart';
import 'package:app/domain/dtos/metadata_candidate.dart';
import 'package:app/domain/entities/song.dart';
import 'package:app/domain/services/metadata_enrichment_policy.dart';
import 'package:app/domain/services/metadata_match_scorer.dart';
import 'package:app/domain/value_objects/confidence_score.dart';
import 'package:dio/dio.dart';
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
  group('ApiRateLimiter', () {
    test('spaces musicbrainz calls by ~1 second', () async {
      final limiter = ApiRateLimiter();
      final sw = Stopwatch()..start();
      await limiter.waitTurn('musicbrainz');
      await limiter.waitTurn('musicbrainz');
      sw.stop();
      expect(sw.elapsedMilliseconds, greaterThanOrEqualTo(1000));
    });
  });

  group('ProviderHttpClient cache-first', () {
    late AppDatabase db;
    late ProviderHttpClient client;
    var hits = 0;

    setUp(() {
      hits = 0;
      db = AppDatabase.forTesting(NativeDatabase.memory());
      final dio = Dio();
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            hits++;
            handler.resolve(
              Response<String>(
                requestOptions: options,
                data: '{"ok":true}',
                statusCode: 200,
              ),
            );
          },
        ),
      );
      client = ProviderHttpClient.forTesting(
        ProviderResponseCacheStore(db),
        ApiRateLimiter(),
        _SilentLogger(),
        dio,
      );
    });

    tearDown(() async {
      await db.close();
    });

    test('serves cached body without second network call', () async {
      final first = await client
          .getJson(
            providerId: 'acoustid',
            url: 'https://example.test/lookup',
            query: {'q': '1'},
          )
          .run();
      expect(first.isRight(), isTrue);

      final second = await client
          .getJson(
            providerId: 'acoustid',
            url: 'https://example.test/lookup',
            query: {'q': '1'},
          )
          .run();
      expect(second.isRight(), isTrue);
      expect(hits, 1);
    });
  });

  group('MetadataMatchScorer / EnrichmentPolicy', () {
    const scorer = MetadataMatchScorer();
    final policy = MetadataEnrichmentPolicy(scorer: scorer);

    const local = Song(
      id: 's1',
      filePath: '/a.mp3',
      title: 'Bohemian Rhapsody',
    );

    test('scores exact title highly and auto-repairs above 95 with fingerprint',
        () {
      final candidate = MetadataCandidate(
        providerId: 'acoustid',
        title: 'Bohemian Rhapsody',
        artistName: 'Queen',
        confidence: const ConfidenceScore(value: 0.99),
      );
      final decision = scorer.decide(
        local: local,
        candidate: candidate,
        localArtistName: 'Queen',
        fingerprintScore: 0.99,
      );
      expect(decision.score, greaterThan(95));
      expect(decision.action, MatchAction.autoRepair);
    });

    test('flags low scores for review', () {
      final candidate = MetadataCandidate(
        providerId: 'musicbrainz',
        title: 'Totally Different Song',
        confidence: const ConfidenceScore(value: 0.2),
      );
      final decision = scorer.decide(local: local, candidate: candidate);
      expect(decision.score, lessThan(80));
      expect(decision.action, MatchAction.needsReview);
    });

    test('policy returns needsReview for weak candidates', () {
      final result = policy.evaluate(
        local: local,
        candidates: [
          const MetadataCandidate(
            providerId: 'musicbrainz',
            title: 'Unrelated',
            confidence: ConfidenceScore(value: 0.1),
          ),
        ],
      );
      expect(result.isRight(), isTrue);
      result.match(
        (_) => fail('expected Right'),
        (d) => expect(d.action, MatchAction.needsReview),
      );
    });
  });
}
