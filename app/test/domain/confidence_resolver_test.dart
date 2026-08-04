import 'package:app/core/errors/app_failure.dart';
import 'package:app/domain/dtos/metadata_candidate.dart';
import 'package:app/domain/services/confidence_resolver.dart';
import 'package:app/domain/value_objects/confidence_score.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ConfidenceScore', () {
    test('rejects out-of-range values', () {
      final low = ConfidenceScore.create(-0.1);
      final high = ConfidenceScore.create(1.1);

      expect(low.isLeft(), isTrue);
      expect(high.isLeft(), isTrue);
      low.match(
        (f) => expect(f, isA<ValidationFailure>()),
        (_) => fail('expected Left'),
      );
    });

    test('accepts boundary values', () {
      expect(ConfidenceScore.create(0).isRight(), isTrue);
      expect(ConfidenceScore.create(1).isRight(), isTrue);
    });

    test('meetsThreshold compares correctly', () {
      final score = ConfidenceScore.create(0.9).getOrElse(
        (l) => throw StateError(l.message),
      );
      expect(score.meetsThreshold(0.85), isTrue);
      expect(score.meetsThreshold(0.95), isFalse);
    });
  });

  group('ConfidenceResolver', () {
    const resolver = ConfidenceResolver(autoApplyThreshold: 0.85);

    MetadataCandidate candidate({
      required String providerId,
      required double confidence,
      String title = 'Song',
      String artist = 'Artist',
    }) {
      return MetadataCandidate(
        providerId: providerId,
        title: title,
        artistName: artist,
        confidence: ConfidenceScore(value: confidence),
      );
    }

    test('returns ConflictFailure when empty', () {
      final result = resolver.resolveBest(const []);
      expect(result.isLeft(), isTrue);
      result.match(
        (f) => expect(f, isA<ConflictFailure>()),
        (_) => fail('expected Left'),
      );
    });

    test('rejects best candidate below threshold', () {
      final result = resolver.resolveBest([
        candidate(providerId: 'a', confidence: 0.7),
      ]);
      expect(result.isLeft(), isTrue);
    });

    test('selects high-confidence undisputed winner', () {
      final result = resolver.resolveBest([
        candidate(providerId: 'musicbrainz', confidence: 0.95),
        candidate(providerId: 'spotify', confidence: 0.6),
      ]);

      expect(result.isRight(), isTrue);
      result.match(
        (_) => fail('expected Right'),
        (best) => expect(best.providerId, 'musicbrainz'),
      );
    });

    test('flags close disagreeing providers as conflict', () {
      final result = resolver.resolveBest([
        candidate(
          providerId: 'musicbrainz',
          confidence: 0.9,
          title: 'Song A',
        ),
        candidate(
          providerId: 'spotify',
          confidence: 0.88,
          title: 'Song B',
        ),
      ]);

      expect(result.isLeft(), isTrue);
      result.match(
        (f) => expect(f, isA<ConflictFailure>()),
        (_) => fail('expected Left'),
      );
    });

    test('aggregates agreement scores', () {
      final aggregated = resolver.aggregateAgreement(
        scores: const [
          ConfidenceScore(value: 0.8),
          ConfidenceScore(value: 1.0),
        ],
      );

      expect(aggregated.isRight(), isTrue);
      aggregated.match(
        (_) => fail('expected Right'),
        (score) => expect(score.value, closeTo(0.9, 0.0001)),
      );
    });
  });
}
