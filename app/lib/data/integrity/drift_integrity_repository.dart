import 'dart:convert';

import 'package:app/core/errors/app_failure.dart';
import 'package:app/core/logging/app_logger.dart';
import 'package:app/db/app_database.dart';
import 'package:app/domain/entities/audio_analysis.dart';
import 'package:app/domain/entities/corrupted_file_log.dart';
import 'package:app/domain/entities/duplicate_group.dart';
import 'package:app/domain/repositories/i_integrity_repository.dart';
import 'package:drift/drift.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: IIntegrityRepository)
class DriftIntegrityRepository implements IIntegrityRepository {
  DriftIntegrityRepository(this._db, this._logger);

  final AppDatabase _db;
  final AppLogger _logger;

  @override
  AppTask<AudioAnalysis> upsertAnalysis(AudioAnalysis analysis) {
    return TaskEither.tryCatch(
      () async {
        await _db.into(_db.audioAnalysisRecords).insertOnConflictUpdate(
              AudioAnalysisRecordsCompanion.insert(
                songId: analysis.songId,
                audioPayloadSha256: Value(analysis.audioPayloadSha256),
                acousticFingerprint: Value(analysis.acousticFingerprint),
                durationMs: Value(analysis.durationMs),
                bitrateKbps: Value(analysis.bitrateKbps),
                format: Value(analysis.format),
                isLossless: Value(analysis.isLossless),
                isCorrupted: Value(analysis.isCorrupted),
                corruptionReasons: Value(analysis.corruptionReasons),
                analyzedAt: analysis.analyzedAt,
              ),
            );
        _logger.debug('Audio analysis upserted: ${analysis.songId}');
        return analysis;
      },
      _mapError,
    );
  }

  @override
  AppTask<AudioAnalysis?> findAnalysisBySongId(String songId) {
    return TaskEither.tryCatch(
      () async {
        final row = await (_db.select(_db.audioAnalysisRecords)
              ..where((t) => t.songId.equals(songId)))
            .getSingleOrNull();
        return row == null ? null : _analysisFromRow(row);
      },
      _mapError,
    );
  }

  @override
  AppTask<List<AudioAnalysis>> listAnalyses({
    int limit = 500,
    int offset = 0,
  }) {
    return TaskEither.tryCatch(
      () async {
        final rows = await (_db.select(_db.audioAnalysisRecords)
              ..limit(limit, offset: offset))
            .get();
        return rows.map(_analysisFromRow).toList(growable: false);
      },
      _mapError,
    );
  }

  @override
  AppTask<DuplicateGroup> upsertDuplicateGroup(DuplicateGroup group) {
    return TaskEither.tryCatch(
      () async {
        await _db.transaction(() async {
          await _db.into(_db.duplicateGroupRecords).insertOnConflictUpdate(
                DuplicateGroupRecordsCompanion.insert(
                  id: group.id,
                  matchStrategy: group.matchStrategy.name,
                  recommendedSongId: Value(group.recommendedSongId),
                  createdAt: group.createdAt,
                  updatedAt: Value(group.updatedAt),
                ),
              );
          await (_db.delete(_db.duplicateGroupMemberRecords)
                ..where((t) => t.groupId.equals(group.id)))
              .go();
          for (final member in group.members) {
            await _db.into(_db.duplicateGroupMemberRecords).insert(
                  DuplicateGroupMemberRecordsCompanion.insert(
                    groupId: group.id,
                    songId: member.songId,
                    qualityScore: Value(member.qualityScore),
                    isRecommended: Value(member.isRecommended),
                  ),
                );
          }
        });
        _logger.debug('Duplicate group upserted: ${group.id}');
        return group;
      },
      _mapError,
    );
  }

  @override
  AppTask<List<DuplicateGroup>> listDuplicateGroups({int limit = 200}) {
    return TaskEither.tryCatch(
      () async {
        final groups = await (_db.select(_db.duplicateGroupRecords)
              ..orderBy([(t) => OrderingTerm.desc(t.createdAt)])
              ..limit(limit))
            .get();
        final result = <DuplicateGroup>[];
        for (final g in groups) {
          final members = await (_db.select(_db.duplicateGroupMemberRecords)
                ..where((t) => t.groupId.equals(g.id)))
              .get();
          result.add(
            DuplicateGroup(
              id: g.id,
              matchStrategy: DuplicateMatchStrategy.values.byName(
                g.matchStrategy,
              ),
              recommendedSongId: g.recommendedSongId,
              members: [
                for (final m in members)
                  DuplicateGroupMember(
                    songId: m.songId,
                    qualityScore: m.qualityScore,
                    isRecommended: m.isRecommended,
                  ),
              ],
              createdAt: g.createdAt,
              updatedAt: g.updatedAt,
            ),
          );
        }
        return result;
      },
      _mapError,
    );
  }

  @override
  AppTask<Unit> clearDuplicateGroups() {
    return TaskEither.tryCatch(
      () async {
        await _db.transaction(() async {
          await _db.delete(_db.duplicateGroupMemberRecords).go();
          await _db.delete(_db.duplicateGroupRecords).go();
        });
        return unit;
      },
      _mapError,
    );
  }

  @override
  AppTask<CorruptedFileLog> logCorruption(CorruptedFileLog log) {
    return TaskEither.tryCatch(
      () async {
        await _db.into(_db.corruptedFileRecords).insertOnConflictUpdate(
              CorruptedFileRecordsCompanion.insert(
                id: log.id,
                filePath: log.filePath,
                songId: Value(log.songId),
                reasonsJson: jsonEncode(log.reasons),
                detectedAt: log.detectedAt,
                inspectionJson: Value(log.inspectionJson),
              ),
            );
        _logger.debug('Corruption logged: ${log.filePath}');
        return log;
      },
      _mapError,
    );
  }

  @override
  AppTask<List<CorruptedFileLog>> listCorruptedFiles({int limit = 200}) {
    return TaskEither.tryCatch(
      () async {
        final rows = await (_db.select(_db.corruptedFileRecords)
              ..orderBy([(t) => OrderingTerm.desc(t.detectedAt)])
              ..limit(limit))
            .get();
        return rows.map(_corruptionFromRow).toList(growable: false);
      },
      _mapError,
    );
  }

  AudioAnalysis _analysisFromRow(AudioAnalysisRecord row) {
    return AudioAnalysis(
      songId: row.songId,
      audioPayloadSha256: row.audioPayloadSha256,
      acousticFingerprint: row.acousticFingerprint,
      durationMs: row.durationMs,
      bitrateKbps: row.bitrateKbps,
      format: row.format,
      isLossless: row.isLossless,
      isCorrupted: row.isCorrupted,
      corruptionReasons: row.corruptionReasons,
      analyzedAt: row.analyzedAt,
    );
  }

  CorruptedFileLog _corruptionFromRow(CorruptedFileRecord row) {
    List<String> reasons;
    try {
      final decoded = jsonDecode(row.reasonsJson);
      reasons = decoded is List
          ? decoded.map((e) => e.toString()).toList()
          : [row.reasonsJson];
    } on FormatException {
      reasons = [row.reasonsJson];
    }
    return CorruptedFileLog(
      id: row.id,
      filePath: row.filePath,
      songId: row.songId,
      reasons: reasons,
      detectedAt: row.detectedAt,
      inspectionJson: row.inspectionJson,
    );
  }

  AppFailure _mapError(Object error, StackTrace stackTrace) {
    if (error is AppFailure) {
      return error;
    }
    return InfrastructureFailure(
      'Integrity persistence failed',
      cause: error,
    );
  }
}
