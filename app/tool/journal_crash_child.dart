import 'dart:async';
import 'dart:ffi';
import 'dart:io';

import 'package:app/data/job_queue/file_operation_journal.dart';
import 'package:app/db/app_database.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;

DynamicLibrary? _sqliteLibrary;

void _loadWindowsSqliteAsset() {
  if (!Platform.isWindows) return;
  final path = p.join(
    Directory.current.path,
    'build',
    'native_assets',
    'windows',
    'sqlite3.dll',
  );
  if (!File(path).existsSync()) {
    throw StateError('prepared SQLite native asset not found: $path');
  }
  _sqliteLibrary = DynamicLibrary.open(path);
  if (_sqliteLibrary == null) throw StateError('SQLite asset did not load');
}

Future<void> main(List<String> args) async {
  if (args.length != 4) {
    throw ArgumentError('expected database, media, marker, and phase');
  }
  _loadWindowsSqliteAsset();
  final database = AppDatabase.forTesting(NativeDatabase(File(args[0])));
  final keepAlive = Timer.periodic(const Duration(seconds: 1), (_) {});
  try {
    final journal = FileOperationJournal(database);
    final phase = FileOperationPhase.values.byName(args[3]);
    await journal.prepare('child-crash', {'beforePath': args[1]});
    for (final step in FileOperationPhase.values.skip(1).take(phase.index)) {
      await journal.advance('child-crash', step);
    }
    final marker = File(args[2]);
    final temporaryMarker = File('${marker.path}.tmp');
    await temporaryMarker.writeAsString('${phase.name}\n', flush: true);
    await temporaryMarker.rename(marker.path);
    // The parent test terminates this process after observing the durable
    // marker. Keeping the isolate alive makes the termination a real process
    // kill rather than a normal shutdown.
    await Completer<void>().future;
  } finally {
    keepAlive.cancel();
    await database.close();
  }
}
