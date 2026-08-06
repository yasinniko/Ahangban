import 'package:app/core/logging/app_logger.dart';
import 'package:app/data/integrity/drift_integrity_repository.dart';
import 'package:app/db/app_database.dart';
import 'package:app/domain/entities/audio_analysis.dart';
import 'package:app/domain/entities/corrupted_file_log.dart';
import 'package:app/domain/entities/duplicate_group.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

class _SilentLogger extends AppLoggerBase {
  @override
  void debug(String message, {Object? error, StackTrace? stackTrace}) {}

  @override
  void error(String message, {Object? error, StackTrace? stackTrace}) {}

  @override
  void performance(String message, {Duration? duration, Object? error}) {}
}

void main() {
  late AppDatabase db;
  late DriftIntegrityRepository repo;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repo = DriftIntegrityRepository(db, _SilentLogger());
  });

  tearDown(() async {
    await db.close();
  });

  test('persists audio analysis and corruption logs', () async {
    final analysis = AudioAnalysis(
      songId: 's1',
      audioPayloadSha256: 'deadbeef',
      format: 'mp3',
      bitrateKbps: 320,
      analyzedAt: DateTime.utc(2026, 8, 7),
    );
    final saved = await repo.upsertAnalysis(analysis).run();
    expect(saved.isRight(), isTrue);

    final loaded = await repo.findAnalysisBySongId('s1').run();
    expect(
      loaded.getOrElse((l) => throw StateError(l.message))?.audioPayloadSha256,
      'deadbeef',
    );

    final log = CorruptedFileLog(
      id: 'c1',
      filePath: r'C:\bad.mp3',
      songId: 's1',
      reasons: const ['broken_mpeg_frame_sync'],
      detectedAt: DateTime.utc(2026, 8, 7),
    );
    await repo.logCorruption(log).run();
    final listed = await repo.listCorruptedFiles().run();
    expect(listed.getOrElse((l) => throw StateError(l.message)), hasLength(1));
  });

  test('persists duplicate groups with members', () async {
    final group = DuplicateGroup(
      id: 'g1',
      matchStrategy: DuplicateMatchStrategy.audioHash,
      recommendedSongId: 's1',
      members: const [
        DuplicateGroupMember(
          songId: 's1',
          qualityScore: 10,
          isRecommended: true,
        ),
        DuplicateGroupMember(songId: 's2', qualityScore: 5),
      ],
      createdAt: DateTime.utc(2026, 8, 7),
    );
    await repo.upsertDuplicateGroup(group).run();
    final listed = await repo.listDuplicateGroups().run();
    final groups = listed.getOrElse((l) => throw StateError(l.message));
    expect(groups, hasLength(1));
    expect(groups.first.members, hasLength(2));
    expect(groups.first.recommendedSongId, 's1');
  });
}
