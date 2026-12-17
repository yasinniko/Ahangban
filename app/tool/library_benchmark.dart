import 'dart:io';
import 'dart:math';

import 'package:app/core/logging/app_logger.dart';
import 'package:app/data/scanner/local_directory_scanner.dart';
import 'package:app/db/app_database.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;

Future<void> main(List<String> args) async {
  final count = int.parse(args.single);
  if (count < 1 || count > 100000) throw ArgumentError.value(count);
  final root = await Directory.systemTemp.createTemp('ahangban-benchmark-');
  final library = Directory(p.join(root.path, 'library'));
  final dbFile = File(p.join(root.path, 'benchmark.sqlite'));
  final db = AppDatabase.forTesting(NativeDatabase(dbFile));
  try {
    // Mono, PCM16, 44100 Hz, one silent sample. Creation is excluded from timing.
    const wav = [
      82,
      73,
      70,
      70,
      38,
      0,
      0,
      0,
      87,
      65,
      86,
      69,
      102,
      109,
      116,
      32,
      16,
      0,
      0,
      0,
      1,
      0,
      1,
      0,
      68,
      172,
      0,
      0,
      136,
      88,
      1,
      0,
      2,
      0,
      16,
      0,
      100,
      97,
      116,
      97,
      2,
      0,
      0,
      0,
      0,
      0,
    ];
    for (var first = 0; first < count; first += 1000) {
      final folder = Directory(p.join(library.path, 'album-${first ~/ 1000}'));
      await folder.create(recursive: true);
      for (var index = first; index < min(count, first + 1000); index++) {
        await File(p.join(folder.path, 'قطعه-$index.wav')).writeAsBytes(wav);
      }
    }

    final clock = Stopwatch()..start();
    final scanner = LocalDirectoryScanner(_Logger());
    var scanned = 0;
    await for (final _ in scanner.scan(library.path)) {
      scanned++;
    }
    final scanUs = clock.elapsedMicroseconds;
    if (scanned != count) {
      throw StateError('Expected $count files, saw $scanned');
    }

    final rows = <SongRecordsCompanion>[];
    clock.reset();
    await for (final file in scanner.scan(library.path)) {
      rows.add(
        SongRecordsCompanion.insert(
          id: p.basenameWithoutExtension(file.path),
          filePath: file.path,
          title: p.basenameWithoutExtension(file.path),
        ),
      );
      if (rows.length == 500) {
        await db.batch((batch) => batch.insertAll(db.songRecords, rows));
        rows.clear();
      }
    }
    if (rows.isNotEmpty) {
      await db.batch((batch) => batch.insertAll(db.songRecords, rows));
    }
    final indexUs = clock.elapsedMicroseconds;
    final latencies = <int>[];
    for (var index = 0; index < 50; index++) {
      clock.reset();
      await (db.select(db.songRecords)
            ..where((table) => table.title.contains('قطعه-1'))
            ..orderBy([(table) => OrderingTerm.asc(table.title)])
            ..limit(50))
          .get();
      latencies.add(clock.elapsedMicroseconds);
    }
    latencies.sort();
    final results = [
      count,
      scanUs,
      (count * 1000000 / scanUs).toStringAsFixed(0),
      indexUs,
      ProcessInfo.maxRss,
      await dbFile.length(),
      latencies[24],
      latencies[47],
    ];
    stdout.writeln(results.join(','));
  } finally {
    await db.close();
    await root.delete(recursive: true);
  }
}

class _Logger extends AppLoggerBase {
  @override
  void debug(String message, {Object? error, StackTrace? stackTrace}) {}

  @override
  void error(String message, {Object? error, StackTrace? stackTrace}) {}

  @override
  void performance(String message, {Duration? duration, Object? error}) {}
}
