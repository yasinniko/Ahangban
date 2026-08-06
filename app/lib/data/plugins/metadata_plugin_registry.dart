import 'package:app/domain/plugins/i_metadata_provider_plugin.dart';
import 'package:injectable/injectable.dart';

/// Resolves independently registered metadata provider plugins.
@lazySingleton
class MetadataPluginRegistry {
  MetadataPluginRegistry(
    @Named('musicbrainz') this._musicBrainz,
    @Named('acoustid') this._acoustId,
  );

  final IMetadataProviderPlugin _musicBrainz;
  final IMetadataProviderPlugin _acoustId;

  List<IMetadataProviderPlugin> get all => [_musicBrainz, _acoustId];

  List<IMetadataProviderPlugin> get enabled =>
      all.where((p) => p.isEnabled).toList(growable: false);

  IMetadataProviderPlugin? byId(String id) {
    for (final plugin in all) {
      if (plugin.id == id) {
        return plugin;
      }
    }
    return null;
  }
}
