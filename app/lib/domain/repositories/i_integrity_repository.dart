import 'package:app/core/errors/app_failure.dart';
import 'package:app/domain/entities/audio_analysis.dart';
import 'package:app/domain/entities/corrupted_file_log.dart';
import 'package:app/domain/entities/duplicate_group.dart';
import 'package:fpdart/fpdart.dart';

/// Persistence for deep analysis, duplicate groups, and corruption logs.
abstract class IIntegrityRepository {
  AppTask<AudioAnalysis> upsertAnalysis(AudioAnalysis analysis);

  AppTask<AudioAnalysis?> findAnalysisBySongId(String songId);

  AppTask<List<AudioAnalysis>> listAnalyses({int limit = 500, int offset = 0});

  AppTask<DuplicateGroup> upsertDuplicateGroup(DuplicateGroup group);

  AppTask<List<DuplicateGroup>> listDuplicateGroups({int limit = 5000});

  AppTask<Unit> clearDuplicateGroups();

  AppTask<Unit> removeDuplicateGroup(String groupId);

  AppTask<DuplicateGroup> updateRecommendedKeep({
    required String groupId,
    required String keepSongId,
  });

  AppTask<CorruptedFileLog> logCorruption(CorruptedFileLog log);

  AppTask<List<CorruptedFileLog>> listCorruptedFiles({
    int limit = 5000,
    bool includeIgnored = false,
  });

  AppTask<Unit> ignoreCorruptedFile(String id);

  AppTask<Unit> deleteCorruptedLog(String id);
}
