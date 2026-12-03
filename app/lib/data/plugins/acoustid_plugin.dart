import 'dart:convert';

import 'package:app/core/config/provider_secrets.dart';
import 'package:app/core/errors/app_failure.dart';
import 'package:app/data/network/provider_http_client.dart';
import 'package:app/data/plugins/toggleable_metadata_plugin.dart';
import 'package:app/domain/dtos/artwork_request.dart';
import 'package:app/domain/dtos/artwork_result.dart';
import 'package:app/domain/dtos/metadata_candidate.dart';
import 'package:app/domain/dtos/metadata_search_query.dart';
import 'package:app/domain/plugins/i_metadata_provider_plugin.dart';
import 'package:app/domain/value_objects/confidence_score.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: IMetadataProviderPlugin)
@Named('acoustid')
class AcoustIdPlugin extends ToggleableMetadataPlugin
    implements IMetadataProviderPlugin {
  AcoustIdPlugin(this._http, this._secrets);

  final ProviderHttpClient _http;
  final ProviderSecrets _secrets;

  static const _base = 'https://api.acoustid.org/v2/lookup';

  @override
  String get id => 'acoustid';

  @override
  String get displayName => 'AcoustID';

  @override
  AppTask<List<MetadataCandidate>> searchMetadata(MetadataSearchQuery query) {
    return TaskEither(() async {
      if (!isEnabled) {
        return Left(disabledFailure(id));
      }
      if (!_secrets.hasAcoustIdKey) {
        return const Left(
          PluginFailure(
            'ACOUSTID_API_KEY is not configured (use --dart-define)',
            pluginId: 'acoustid',
          ),
        );
      }

      final fingerprint = query.fingerprint;
      final duration = query.durationSecs;
      if (fingerprint == null ||
          fingerprint.isEmpty ||
          fingerprint == 'fingerprint_unavailable' ||
          duration == null ||
          duration <= 0) {
        return const Left(
          ValidationFailure(
            'AcoustID requires a valid decoded fingerprint (never upload synthetic raw bytes)',
          ),
        );
      }

      // Cache key includes fingerprint — previously identified tracks reuse cache.
      final bodyResult = await _http
          .getJson(
            providerId: id,
            url: _base,
            query: {
              'client': _secrets.acoustIdApiKey,
              'meta': 'recordings+releasegroups+compress',
              'duration': duration,
              'fingerprint': fingerprint,
            },
            ttl: const Duration(days: 365),
          )
          .run();

      return bodyResult.match(
        Left.new,
        (body) {
          try {
            final decoded = jsonDecode(body) as Map<String, dynamic>;
            if (decoded['status']?.toString() != 'ok') {
              return Left(
                PluginFailure(
                  'AcoustID status=${decoded['status']}',
                  pluginId: id,
                  cause: body,
                ),
              );
            }
            final results =
                (decoded['results'] as List<dynamic>? ?? const [])
                    .cast<Map<String, dynamic>>();
            final candidates = <MetadataCandidate>[];
            for (final result in results) {
              final score =
                  ((result['score'] as num?)?.toDouble() ?? 0.0).clamp(0.0, 1.0);
              final recordings =
                  (result['recordings'] as List<dynamic>? ?? const [])
                      .cast<Map<String, dynamic>>();
              if (recordings.isEmpty) {
                candidates.add(
                  MetadataCandidate(
                    providerId: id,
                    externalId: result['id']?.toString(),
                    confidence: ConfidenceScore(value: score),
                  ),
                );
                continue;
              }
              for (final recording in recordings) {
                candidates.add(_mapRecording(recording, score));
              }
            }
            return Right(candidates);
          } catch (error) {
            return Left(
              PluginFailure(
                'Failed to parse AcoustID response',
                pluginId: id,
                cause: error,
              ),
            );
          }
        },
      );
    });
  }

  @override
  AppTask<ArtworkResult> fetchArtwork(ArtworkRequest request) {
    return TaskEither(() async {
      if (!isEnabled) {
        return Left(disabledFailure(id));
      }
      return const Left(
        UnimplementedFailure('AcoustID does not serve artwork directly'),
      );
    });
  }

  MetadataCandidate _mapRecording(Map<String, dynamic> json, double score) {
    final artists = (json['artists'] as List<dynamic>? ?? const [])
        .cast<Map<String, dynamic>>();
    final artistName = artists
        .map((a) => a['name']?.toString() ?? '')
        .where((s) => s.isNotEmpty)
        .join(' & ');
    final releaseGroups =
        (json['releasegroups'] as List<dynamic>? ?? const [])
            .cast<Map<String, dynamic>>();
    final albumTitle =
        releaseGroups.isEmpty ? null : releaseGroups.first['title']?.toString();

    return MetadataCandidate(
      providerId: id,
      title: json['title']?.toString(),
      artistName: artistName.isEmpty ? null : artistName,
      albumTitle: albumTitle,
      confidence: ConfidenceScore(value: score),
    );
  }
}
