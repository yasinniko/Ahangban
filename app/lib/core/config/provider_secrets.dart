import 'package:injectable/injectable.dart';

/// Secure provider configuration.
///
/// API keys are NEVER hardcoded or printed in logs/reports.
/// Read from local settings or `--dart-define` at runtime.
@lazySingleton
class ProviderSecrets {
  const ProviderSecrets([this._runtimeAcoustIdKey]);

  final String? _runtimeAcoustIdKey;

  /// AcoustID client API key (required for live AcoustID lookups).
  String get acoustIdApiKey {
    if (_runtimeAcoustIdKey != null &&
        _runtimeAcoustIdKey.trim().isNotEmpty) {
      return _runtimeAcoustIdKey.trim();
    }
    return const String.fromEnvironment(
      'ACOUSTID_API_KEY',
      defaultValue: '',
    );
  }

  /// MusicBrainz requires a descriptive User-Agent.
  String get musicBrainzUserAgent => const String.fromEnvironment(
        'MUSICBRAINZ_USER_AGENT',
        defaultValue: 'Ahangban/1.0.0 (offline-first music library manager)',
      );

  bool get hasAcoustIdKey => acoustIdApiKey.trim().isNotEmpty;
}
