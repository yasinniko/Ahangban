import 'dart:io';
import 'dart:typed_data';

import 'package:app/src/rust/api/audio_inspector.dart';
import 'package:app/src/rust/api/audio_parser.dart';
import 'package:app/src/rust/api/tag_editor.dart';
import 'package:app/src/rust/frb_generated.dart';
import 'package:flutter_rust_bridge/flutter_rust_bridge_for_generated.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Rust FFI Headless Tests', () {
    late Directory tempDir;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('ahangban_rust_ffi_');
    });

    tearDown(() async {
      if (tempDir.existsSync()) {
        tempDir.deleteSync(recursive: true);
      }
    });

    test('Audio Inspector FFI', () async {
      final libPath = Platform.isWindows
          ? 'rust/target/debug/musesync_audio.dll'
          : 'rust/target/debug/libmusesync_audio.so';

      if (!File(libPath).existsSync()) {
        markTestSkipped(
          'run cargo build in app/rust first ($libPath not found)',
        );
        return;
      }

      await RustLib.init(externalLibrary: ExternalLibrary.open(libPath));

      // Ordinary native IO failures are returned over the bridge.
      await expectLater(
        readAudioTags(path: '${tempDir.path}/missing.mp3'),
        throwsA(
          isA<String>().having(
            (message) => message,
            'message',
            contains('file not found'),
          ),
        ),
      );

      // 1. Valid WAV
      final validFile = File('${tempDir.path}/valid.wav');
      final validData = [
        0x52, 0x49, 0x46, 0x46, // RIFF
        0x24, 0x00, 0x00, 0x00, // Size
        0x57, 0x41, 0x56, 0x45, // WAVE
        0x66, 0x6D, 0x74, 0x20, // fmt
        0x10, 0x00, 0x00, 0x00,
        0x01, 0x00, 0x01, 0x00, // PCM, 1 Channel
        0x44, 0xAC, 0x00, 0x00, // 44100 Hz
        0x88, 0x58, 0x01, 0x00, // Byte Rate
        0x02, 0x00, 0x10, 0x00, // Block Align, 16 Bits
        0x64, 0x61, 0x74, 0x61, // data
        0x00, 0x10, 0x00, 0x00, // Size 4096 (but writing less for test)
        0x00, 0x00, 0x00, 0x00,
      ];
      validFile.writeAsBytesSync(validData);

      final validRes = await inspectAudioFile(path: validFile.path);
      expect(
        validRes.isCorrupted,
        isTrue,
      ); // It's truncated actually because I wrote less data than size!
      // To make it valid, I should write the exact data chunk size or change the size.
      // Let's just write truncated and expect true, or properly form it.

      // Let's make a truly valid one
      final trueValidFile = File('${tempDir.path}/true_valid.wav');
      final trueValidData = [
        0x52, 0x49, 0x46, 0x46,
        0x24, 0x00, 0x00, 0x00,
        0x57, 0x41, 0x56, 0x45,
        0x66, 0x6D, 0x74, 0x20,
        0x10, 0x00, 0x00, 0x00,
        0x01, 0x00, 0x01, 0x00,
        0x44, 0xAC, 0x00, 0x00,
        0x88, 0x58, 0x01, 0x00,
        0x02, 0x00, 0x10, 0x00,
        0x64, 0x61, 0x74, 0x61,
        0x02, 0x00, 0x00, 0x00, // 2 bytes of data
        0x00, 0x00,
      ];
      trueValidFile.writeAsBytesSync(trueValidData);

      final trueRes = await inspectAudioFile(path: trueValidFile.path);
      expect(trueRes.isCorrupted, isFalse);
      expect(trueRes.format, 'wav');
      expect(trueRes.isLossless, isTrue);

      // 2. Truncated WAV
      final truncatedRes = await inspectAudioFile(path: validFile.path);
      expect(truncatedRes.isCorrupted, isTrue);
      expect(truncatedRes.corruptionReasons, contains('truncated'));

      // Exercise the real fingerprint result across the native bridge.
      final fingerprintFile = File('${tempDir.path}/fingerprint.wav');
      const rate = 11025;
      const frames = rate * 16;
      final bytes = ByteData(44 + frames * 2);
      void ascii(int offset, String value) {
        for (var i = 0; i < value.length; i++) {
          bytes.setUint8(offset + i, value.codeUnitAt(i));
        }
      }

      ascii(0, 'RIFF');
      bytes.setUint32(4, 36 + frames * 2, Endian.little);
      ascii(8, 'WAVEfmt ');
      bytes.setUint32(16, 16, Endian.little);
      bytes.setUint16(20, 1, Endian.little);
      bytes.setUint16(22, 1, Endian.little);
      bytes.setUint32(24, rate, Endian.little);
      bytes.setUint32(28, rate * 2, Endian.little);
      bytes.setUint16(32, 2, Endian.little);
      bytes.setUint16(34, 16, Endian.little);
      ascii(36, 'data');
      bytes.setUint32(40, frames * 2, Endian.little);
      var phase = 0;
      const notes = [220, 330, 247, 392, 262, 294, 349, 196];
      for (var i = 0; i < frames; i++) {
        final note = notes[(i ~/ (rate ~/ 2)) % notes.length];
        phase = (phase + note * 65536 ~/ rate) & 65535;
        final tri = (phase - 32768).abs() - 16384;
        final tri2 = (((phase * 3) & 65535) - 32768).abs() - 16384;
        bytes.setInt16(44 + i * 2, tri + (tri2 / 3).floor(), Endian.little);
      }
      fingerprintFile.writeAsBytesSync(bytes.buffer.asUint8List());
      final fingerprint = await generateAcousticFingerprint(
        path: fingerprintFile.path,
      );
      expect(fingerprint.algorithm, 'chromaprint');
      expect(fingerprint.durationSecs, 16.0);
      expect(fingerprint.fingerprint, isNotEmpty);
      await expectLater(
        generateAcousticFingerprint(path: '${tempDir.path}/missing.wav'),
        throwsA(isA<String>()),
      );
    });
  });
}
