// Standalone synthetic header checks, also called by the Flutter test runner.
import 'dart:io';

import 'package:app/data/job_queue/audio_import_header.dart';

void verifyAudioImportHeaders() {
  void check(String extension, List<int> bytes, String? expected) {
    final result = audioImportHeaderError(extension, bytes);
    if ((expected == null && result != null) ||
        (expected != null && (result == null || !result.contains(expected)))) {
      throw StateError('Unexpected header result for $extension: $result');
    }
  }

  final riff = 'RIFF0000WAVE'.codeUnits;
  final flac = 'fLaC'.codeUnits;
  final ogg = 'OggS'.codeUnits;
  final id3 = 'ID3'.codeUnits;
  final ftyp = '0000ftyp'.codeUnits;
  final aiff = 'FORM0000AIFF'.codeUnits;
  final aifc = 'FORM0000AIFC'.codeUnits;
  final adif = 'ADIF'.codeUnits;
  final asf = [
    48,
    38,
    178,
    117,
    142,
    102,
    207,
    17,
    166,
    217,
    0,
    170,
    0,
    98,
    206,
    108,
  ];
  final invalid = 'not audio'.codeUnits;

  check('.mp3', [], 'empty (0 bytes)');
  check('.mp3', ogg, 'does not match the Ogg header');
  check('.mp3', flac, 'does not match the FLAC header');
  check('.mp3', riff, 'does not match the RIFF/WAVE header');
  check('.mp3', ftyp, 'does not match the ISO Base Media (ftyp) header');
  check('.mp3', aiff, 'does not match the AIFF/AIFF-C header');
  check('.mp3', adif, 'does not match the ADIF header');
  check('.mp3', asf, 'does not match the ASF header');
  check('.wav', id3, 'does not match the ID3 tag header');
  check('.mp3', invalid, 'Unknown or invalid audio header');
  check('.mp3', [0x49, 0x44], 'Unknown or invalid audio header');
  check('.wav', [0xff, 0xf1], 'Unknown or invalid audio header');
  check('.wav', 'RIFF0000'.codeUnits, 'Unknown or invalid audio header');
  check('.mp3', id3, null); // Matching tag is not proof of valid MP3.
  check('.mp3', [0xff, 0xe0], null);
  check('.aac', [0xff, 0xf1], null);
  check('.aac', adif, null);
  check('.wav', riff, null);
  check('.flac', flac, null);
  check('.ogg', ogg, null);
  check('.opus', ogg, null);
  check('.m4a', ftyp, null);
  check('.alac', ftyp, null);
  check('.aif', aiff, null);
  check('.aiff', aifc, null);
  check('.wma', asf, null);
  check('.unknown', id3, 'does not match the ID3 tag header');

  // Exhaustive sync-byte behavior preservation: the original MP3/AAC
  // masks overlap. The diagnostics change must not change either predicate.
  for (var first = 0; first < 256; first++) {
    for (var second = 0; second < 256; second++) {
      final bytes = [first, second];
      final oldMp3 = first == 0xff && (second & 0xe0) == 0xe0;
      final oldAac = first == 0xff && (second & 0xf6) == 0xf0;
      if ((audioImportHeaderError('.mp3', bytes) == null) != oldMp3 ||
          (audioImportHeaderError('.aac', bytes) == null) != oldAac) {
        throw StateError('Changed MP3/AAC sync acceptance: $bytes');
      }
    }
  }
}

void main() {
  verifyAudioImportHeaders();
  stdout.writeln(
    '27 synthetic header cases and 131072 sync predicate comparisons passed',
  );
}
