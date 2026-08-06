import 'package:injectable/injectable.dart';

/// Secure provider configuration.
///
/// API keys are NEVER hardcoded. Supply via `--dart-define` at build/run time:
/// `flutter run --dart-define=ACOUSTID_API_KEY=... --dart-define=MUSICBRAINZ_USER_AGENT=...`
@lazySingleton
class ProviderSecrets {
  const ProviderSecrets();

  /// AcoustID client API key (required for live AcoustID lookups).
  String get acoustIdApiKey => const String.fromEnvironment(
        'ACOUSTID_API_KEY',
        defaultValue: '',
      );

  /// MusicBrainz requires a descriptive User-Agent.
  String get musicBrainzUserAgent => const String.fromEnvironment(
        'MUSICBRAINZ_USER_AGENT',
        defaultValue: 'MuseSync/0.1.0 (offline-first music library manager)',
      );

  bool get hasAcoustIdKey => acoustIdApiKey.trim().isNotEmpty;
}
