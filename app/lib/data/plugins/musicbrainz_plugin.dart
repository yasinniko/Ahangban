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
@Named('musicbrainz')
class MusicBrainzPlugin extends ToggleableMetadataPlugin
    implements IMetadataProviderPlugin {
  MusicBrainzPlugin(this._http, this._secrets);

  final ProviderHttpClient _http;
  final ProviderSecrets _secrets;

  static const _base = 'https://musicbrainz.org/ws/2';

  @override
  String get id => 'musicbrainz';

  @override
  String get displayName => 'MusicBrainz';

  @override
  AppTask<List<MetadataCandidate>> searchMetadata(MetadataSearchQuery query) {
    return TaskEither(() async {
      if (!isEnabled) {
        return Left(disabledFailure(id));
      }

      final lucene = _buildQuery(query);
      if (lucene.isEmpty) {
        return const Left(
          ValidationFailure('MusicBrainz search requires title or artist'),
        );
      }

      final bodyResult = await _http
          .getJson(
            providerId: id,
            url: '$_base/recording',
            query: {
              'query': lucene,
              'fmt': 'json',
              'limit': query.limit,
            },
            headers: {
              'User-Agent': _secrets.musicBrainzUserAgent,
              'Accept': 'application/json',
            },
          )
          .run();

      return bodyResult.match(
        Left.new,
        (body) {
          try {
            final decoded = jsonDecode(body) as Map<String, dynamic>;
            final recordings =
                (decoded['recordings'] as List<dynamic>? ?? const [])
                    .cast<Map<String, dynamic>>();
            final candidates = recordings.map(_mapRecording).toList();
            return Right(candidates);
          } catch (error) {
            return Left(
              PluginFailure(
                'Failed to parse MusicBrainz response',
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
      // Cover Art Archive is the MusicBrainz-adjacent artwork endpoint.
      // Phase 5 returns a structured failure until release MBID wiring lands.
      return const Left(
        UnimplementedFailure(
          'MusicBrainz artwork requires a release MBID (Phase 5+)',
        ),
      );
    });
  }

  String _buildQuery(MetadataSearchQuery query) {
    final parts = <String>[];
    if (query.title case final title? when title.trim().isNotEmpty) {
      parts.add('recording:"${title.trim()}"');
    }
    if (query.artistName case final artist? when artist.trim().isNotEmpty) {
      parts.add('artist:"${artist.trim()}"');
    }
    if (query.albumTitle case final album? when album.trim().isNotEmpty) {
      parts.add('release:"${album.trim()}"');
    }
    return parts.join(' AND ');
  }

  MetadataCandidate _mapRecording(Map<String, dynamic> json) {
    final score = ((json['score'] as num?)?.toDouble() ?? 50) / 100.0;
    final artists = (json['artist-credit'] as List<dynamic>? ?? const [])
        .cast<Map<String, dynamic>>();
    final artistName = artists
        .map((a) => (a['name'] ?? a['artist']?['name'] ?? '').toString())
        .where((s) => s.isNotEmpty)
        .join(' & ');
    final releases = (json['releases'] as List<dynamic>? ?? const [])
        .cast<Map<String, dynamic>>();
    final albumTitle =
        releases.isEmpty ? null : releases.first['title']?.toString();

    return MetadataCandidate(
      providerId: id,
      title: json['title']?.toString(),
      artistName: artistName.isEmpty ? null : artistName,
      albumTitle: albumTitle,
      confidence: ConfidenceScore(value: score.clamp(0.0, 1.0)),
    );
  }
}
