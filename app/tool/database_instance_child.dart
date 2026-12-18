import 'dart:async';
import 'dart:convert';
import 'dart:ffi';
import 'dart:io';

import 'package:app/db/app_database.dart';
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

bool _within(String path, String root) {
  final value = p.normalize(p.absolute(path));
  final base = p.normalize(p.absolute(root));
  return value == base || value.startsWith('$base${p.separator}');
}

Future<void> _publish(File marker, String value) async {
  final temporary = File('${marker.path}.tmp');
  await temporary.writeAsString(value, flush: true);
  await temporary.rename(marker.path);
}

Future<void> main(List<String> args) async {
  if (args.length != 4 || !{'owner', 'contender'}.contains(args[0])) {
    throw ArgumentError('expected owner|contender, marker, profile, sandbox');
  }
  final mode = args[0];
  final marker = File(args[1]);
  _loadWindowsSqliteAsset();
  final profile = p.absolute(args[2]);
  final sandbox = p.absolute(args[3]);
  final resolvedDatabaseDirectory = AppDatabase.databaseDirectoryPath;
  if (!_within(resolvedDatabaseDirectory, profile) ||
      !_within(Directory.systemTemp.path, sandbox)) {
    throw StateError(
      'unsafe child paths: database=$resolvedDatabaseDirectory '
      'profile=$profile temp=${Directory.systemTemp.path} sandbox=$sandbox',
    );
  }
  final database = AppDatabase();
  if (mode == 'owner') {
    final keepAlive = Timer.periodic(const Duration(seconds: 1), (_) {});
    try {
      await (database.select(database.appMetas)..limit(1)).get();
      await _publish(marker, 'owner-ready\n');
      await Completer<void>().future;
    } finally {
      keepAlive.cancel();
      await database.close();
    }
    return;
  }

  var opened = false;
  try {
    await (database.select(database.appMetas)..limit(1)).get();
    opened = true;
    await _publish(marker, 'contender-success\n');
  } catch (error, stackTrace) {
    final isLeaseLock =
        error is FileSystemException &&
        (error.path?.endsWith('.instance.lock') ?? false) &&
        error.message.toLowerCase().contains('lock');
    final kind = isLeaseLock ? 'lock-failure' : 'startup-error';
    await _publish(
      marker,
      '$kind:${error.runtimeType}:${jsonEncode(error.toString())}\n',
    );
    stderr.writeln(stackTrace);
    if (kind == 'startup-error') rethrow;
  } finally {
    if (opened) await database.close();
  }
}
