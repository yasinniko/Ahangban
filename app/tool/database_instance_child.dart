import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:app/db/app_database.dart';

Future<void> main(List<String> args) async {
  if (args.length != 3 || !{'owner', 'contender'}.contains(args[0])) {
    throw ArgumentError('expected owner|contender, marker, and profile');
  }
  final mode = args[0];
  final marker = File(args[1]);
  final database = AppDatabase();
  if (mode == 'owner') {
    final keepAlive = Timer.periodic(const Duration(seconds: 1), (_) {});
    try {
      await (database.select(database.appMetas)..limit(1)).get();
      await marker.writeAsString('owner-ready\n', flush: true);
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
    await marker.writeAsString('contender-success\n', flush: true);
  } catch (error, stackTrace) {
    final kind = error is FileSystemException
        ? 'lock-failure'
        : 'startup-error';
    await marker.writeAsString(
      '$kind:${error.runtimeType}:${jsonEncode(error.toString())}\n',
      flush: true,
    );
    stderr.writeln(stackTrace);
    if (kind == 'startup-error') rethrow;
  } finally {
    if (opened) await database.close();
  }
}
