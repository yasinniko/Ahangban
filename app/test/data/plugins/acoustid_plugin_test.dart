import 'package:app/core/config/provider_secrets.dart';
import 'package:app/core/errors/app_failure.dart';
import 'package:app/data/network/provider_http_client.dart';
import 'package:app/data/plugins/acoustid_plugin.dart';
import 'package:app/domain/dtos/metadata_search_query.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';

class MockProviderHttpClient implements ProviderHttpClient {
  String? capturedKey;
  Map<String, dynamic>? capturedQuery;

  @override
  AppTask<String> getJson({
    required String providerId,
    required String url,
    Map<String, dynamic>? query,
    Map<String, String>? headers,
    Duration? ttl,
    bool forceRefresh = false,
  }) {
    return TaskEither(() async {
      capturedQuery = query;
      capturedKey = query?['client']?.toString();
      return const Right('''
{
  "status": "ok",
  "results": [
    {
      "id": "mock-acoustid-123",
      "score": 0.95,
      "recordings": [
        {
          "id": "rec-1",
          "title": "Mock Song",
          "artists": [{"name": "Mock Artist"}]
        }
      ]
    }
  ]
}
''');
    });
  }
}

void main() {
  group('AcoustIdPlugin - Secure Key Wiring Unit Test', () {
    test('passes configured key from ProviderSecrets to request without printing key', () async {
      const mockSecretKey = 'mock-acoustid-secret-key-999888';
      final secrets = const ProviderSecrets(mockSecretKey);
      final mockHttp = MockProviderHttpClient();
      final plugin = AcoustIdPlugin(mockHttp, secrets);

      final query = const MetadataSearchQuery(
        fingerprint: 'mock_valid_chromaprint_fp_hash_12345',
        durationSecs: 180,
      );

      final result = await plugin.searchMetadata(query).run();

      expect(result.isRight(), isTrue);
      expect(mockHttp.capturedKey, equals(mockSecretKey));
      expect(secrets.hasAcoustIdKey, isTrue);

      // Verify that key is wired and present in query params
      expect(mockHttp.capturedQuery?['client'], equals(mockSecretKey));

      // Sanity check: Ensure key is NOT leaked or printed in toString or plain outputs
      final debugOutput = plugin.toString();
      expect(debugOutput.contains(mockSecretKey), isFalse);
    });
  });
}
