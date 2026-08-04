import 'package:fpdart/fpdart.dart';

import '../../core/errors/app_failure.dart';
import '../dtos/artwork_request.dart';
import '../dtos/artwork_result.dart';
import '../dtos/metadata_candidate.dart';
import '../dtos/metadata_search_query.dart';

/// Uniform contract for every online metadata provider plugin.
///
/// Implementations live in the data layer. Providers must be independently
/// enableable without changing the domain contract.
abstract class IMetadataProviderPlugin {
  /// Stable unique id (e.g. `musicbrainz`, `spotify`).
  String get id;

  /// Human-readable name for settings/UI.
  String get displayName;

  /// Whether this provider participates in searches/enrichment.
  bool get isEnabled;

  /// Enable or disable this provider independently of others.
  AppTask<Unit> setEnabled(bool enabled);

  /// Search for metadata candidates matching [query].
  AppTask<List<MetadataCandidate>> searchMetadata(MetadataSearchQuery query);

  /// Fetch artwork for a song/album request.
  AppTask<ArtworkResult> fetchArtwork(ArtworkRequest request);
}
