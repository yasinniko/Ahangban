/// Checks only the first bytes against the declared, lower-case extension.
/// A null result is not proof of audio validity: native inspection is still
/// mandatory. This function never interprets a signature as a decoded codec.
String? audioImportHeaderError(String extension, List<int> bytes) {
  if (bytes.isEmpty) return 'Audio file is empty (0 bytes)';
  bool prefix(String signature, [int offset = 0]) =>
      bytes.length >= offset + signature.length &&
      signature.codeUnits.asMap().entries.every(
        (e) => bytes[offset + e.key] == e.value,
      );
  final signature = switch (extension) {
    '.wav' => prefix('RIFF') && prefix('WAVE', 8),
    '.flac' => prefix('fLaC'),
    '.mp3' =>
      prefix('ID3') ||
          (bytes.length >= 2 && bytes[0] == 0xff && (bytes[1] & 0xe0) == 0xe0),
    '.ogg' || '.opus' => prefix('OggS'),
    '.m4a' || '.alac' => prefix('ftyp', 4),
    '.aac' =>
      prefix('ADIF') ||
          (bytes.length >= 2 && bytes[0] == 0xff && (bytes[1] & 0xf6) == 0xf0),
    '.aiff' ||
    '.aif' => prefix('FORM') && (prefix('AIFF', 8) || prefix('AIFC', 8)),
    '.wma' =>
      bytes.length >= 16 &&
          List<int>.generate(16, (i) => bytes[i]).join(',') ==
              '48,38,178,117,142,102,207,17,166,217,0,170,0,98,206,108',
    _ => false,
  };
  if (signature) return null;

  // Report only recognizable signatures. MPEG audio and ADTS share sync bits;
  // do not guess a codec from an ambiguous two-byte sync word.
  final detected = switch (true) {
    _ when prefix('RIFF') && prefix('WAVE', 8) => 'RIFF/WAVE',
    _ when prefix('fLaC') => 'FLAC',
    _ when prefix('OggS') => 'Ogg',
    _ when prefix('ftyp', 4) => 'ISO Base Media (ftyp)',
    _ when prefix('FORM') && (prefix('AIFF', 8) || prefix('AIFC', 8)) =>
      'AIFF/AIFF-C',
    _ when prefix('ADIF') => 'ADIF',
    _ when prefix('ID3') => 'ID3 tag',
    _
        when bytes.length >= 16 &&
            List<int>.generate(16, (i) => bytes[i]).join(',') ==
                '48,38,178,117,142,102,207,17,166,217,0,170,0,98,206,108' =>
      'ASF',
    _ => null,
  };
  if (detected != null) {
    return 'Audio extension $extension does not match the $detected header. '
        'Verify the actual format; the header alone does not prove valid audio.';
  }
  return 'Unknown or invalid audio header for $extension. '
      'Verify the file is complete and in the expected format.';
}
