/// Supported audio extensions for MuseSync library scanning.
abstract final class SupportedAudioFormats {
  static const Set<String> extensions = <String>{
    '.mp3',
    '.flac',
    '.wav',
    '.m4a',
    '.aac',
    '.ogg',
    '.opus',
    '.wma',
    '.aiff',
    '.aif',
    '.alac',
  };

  static bool isSupported(String path) {
    final lower = path.toLowerCase();
    for (final ext in extensions) {
      if (lower.endsWith(ext)) {
        return true;
      }
    }
    return false;
  }
}
