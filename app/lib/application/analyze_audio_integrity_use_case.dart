import 'dart:convert';

import 'package:app/core/errors/app_failure.dart';
import 'package:app/core/logging/app_logger.dart';
import 'package:app/domain/entities/audio_analysis.dart';
import 'package:app/domain/entities/corrupted_file_log.dart';
import 'package:app/domain/repositories/i_integrity_repository.dart';
import 'package:app/domain/repositories/i_music_library_repository.dart';
import 'package:app/src/rust/api/audio_inspector.dart';
import 'package:app/src/rust/api/audio_parser.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'package:uuid/uuid.dart';

typedef InspectAudioFn =
    Future<AudioInspectionResult> Function({required String path});
typedef FingerprintFn =
    Future<AcousticFingerprintResult> Function({required String path});

/// Runs deep Rust inspection on a song file and persists analysis / corruption.
@injectable
class AnalyzeAudioIntegrityUseCase {
  AnalyzeAudioIntegrityUseCase(this._library, this._integrity, this._logger)
    : _inspect = inspectAudioFile,
      _fingerprint = generateAcousticFingerprint,
      _uuid = const Uuid();

  AnalyzeAudioIntegrityUseCase.forTesting(
    this._library,
    this._integrity,
    this._logger, {
    required this._inspect,
    required this._fingerprint,
    Uuid? uuid,
  }) : _uuid = uuid ?? const Uuid() {
    _nativeCancellation = false;
  }

  bool get supportsNativeCancellation => _nativeCancellation;
  bool _nativeCancellation = true;

  final IMusicLibraryRepository _library;
  final IIntegrityRepository _integrity;
  final AppLogger _logger;
  final InspectAudioFn _inspect;
  final FingerprintFn _fingerprint;
  final Uuid _uuid;

  AppTask<AudioAnalysis> call({
    required String songId,
    required String filePath,
    BigInt? operationId,
    bool Function()? isCancelled,
  }) {
    return TaskEither(() async {
      final stopwatch = Stopwatch()..start();
      late final AudioInspectionResult inspection;
      try {
        inspection = operationId == null
            ? await _inspect(path: filePath)
            : await inspectAudioOperation(
                path: filePath,
                operationId: operationId,
              );
      } catch (error) {
        if (isCancelled?.call() ?? false) {
          return Left(const JobFailure('Audio operation cancelled'));
        }
        return Left(
          CorruptionFailure(
            'Rust audio inspection crashed for $filePath',
            cause: error,
          ),
        );
      }

      if (!inspection.isReadable) {
        final failure = CorruptionFailure(
          inspection.errorMessage ??
              'Unreadable audio file: ${inspection.corruptionReasons}',
        );
        await _logCorruption(
          songId: songId,
          filePath: filePath,
          inspection: inspection,
        );
        return Left(failure);
      }

      String? fingerprint;
      try {
        final fp = operationId == null
            ? await _fingerprint(path: filePath)
            : await fingerprintAudioOperation(
                path: filePath,
                operationId: operationId,
              );
        fingerprint = fp.fingerprint;
      } catch (_) {
        // Fingerprint is optional; integrity hash still proceeds.
        fingerprint = null;
      }

      if (isCancelled?.call() ?? false) {
        return Left(const JobFailure('Audio operation cancelled'));
      }

      final analysis = AudioAnalysis(
        songId: songId,
        audioPayloadSha256: inspection.audioPayloadSha256,
        acousticFingerprint: fingerprint,
        durationMs: inspection.durationMs?.toInt(),
        bitrateKbps: inspection.bitrateKbps,
        format: inspection.format,
        isLossless: inspection.isLossless,
        isCorrupted: inspection.isCorrupted,
        corruptionReasons: inspection.corruptionReasons,
        analyzedAt: DateTime.now().toUtc(),
      );

      final saved = await _integrity.upsertAnalysis(analysis).run();
      final saveFailure = saved.fold((f) => f, (_) => null);
      if (saveFailure != null) {
        return Left(saveFailure);
      }

      if (inspection.isCorrupted) {
        await _logCorruption(
          songId: songId,
          filePath: filePath,
          inspection: inspection,
        );
      }

      // Refresh song duration when discovered.
      if (analysis.durationMs != null) {
        final existing = await _library.getSongById(songId).run();
        await existing.match((_) async {}, (song) async {
          if (song.durationMs == null) {
            await _library
                .upsertSong(song.copyWith(durationMs: analysis.durationMs))
                .run();
          }
        });
      }

      stopwatch.stop();
      _logger.performance(
        'Integrity scan: $filePath corrupted=${analysis.isCorrupted} '
        'hash=${analysis.audioPayloadSha256}',
        duration: stopwatch.elapsed,
      );
      return Right(analysis);
    });
  }

  Future<void> _logCorruption({
    required String songId,
    required String filePath,
    required AudioInspectionResult inspection,
  }) async {
    final reasons = inspection.corruptionReasons
        .split(';')
        .where((r) => r.isNotEmpty)
        .toList(growable: false);
    await _integrity
        .logCorruption(
          CorruptedFileLog(
            id: _uuid.v4(),
            filePath: filePath,
            songId: songId,
            reasons: reasons.isEmpty
                ? [inspection.errorMessage ?? 'unknown']
                : reasons,
            detectedAt: DateTime.now().toUtc(),
            inspectionJson: jsonEncode({
              'format': inspection.format,
              'fileSizeBytes': inspection.fileSizeBytes.toString(),
              'errorMessage': inspection.errorMessage,
            }),
          ),
        )
        .run();
  }
}
