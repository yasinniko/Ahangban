import 'dart:io';

import 'package:app/data/scanner/supported_audio_formats.dart';
import 'package:app/domain/repositories/i_music_library_repository.dart';
import 'package:app/domain/repositories/indexed_media_paths.dart';
import 'package:path/path.dart' as p;

/// A snapshot of missing indexed paths observed after a successful scan.
/// Paths are retained in the library. Only the first 100 are displayed.
class MissingMediaReport {
  const MissingMediaReport(this.count, this.paths);
  final int count;
  final List<String> paths;
}

class _DirectoryEntries {
  _DirectoryEntries(List<FileSystemEntity> entries)
    : byName = {
        for (final entry in entries)
          p.basename(entry.path).toLowerCase(): entry,
      };

  final Map<String, FileSystemEntity> byName;

  FileSystemEntity? find(String path) => byName[p.basename(path).toLowerCase()];
}

/// Call only after a successful, complete scan of the same root. The current
/// scanner has no depth or ignore filters and does not follow links. If those
/// semantics change, this reporter must use the same scope before being called.
/// A missing component requires a fresh, successful listing of its parent.
/// Unreadable directories and paths through links or junctions are skipped.
class MissingMediaReporter {
  Future<MissingMediaReport?> report(
    String rootPath,
    IMusicLibraryRepository library, {
    bool Function()? isCancelled,
  }) async {
    if (library is! IndexedMediaPaths) return null;
    final indexedPaths = library as IndexedMediaPaths;
    final root = p.normalize(p.absolute(rootPath));
    final entries = <String, _DirectoryEntries>{};
    final confirmed = <String>{};
    final unavailable = <String>{};

    Future<bool> isSafeDirectory(String directory) async {
      var current = directory;
      try {
        while (true) {
          if (await FileSystemEntity.type(current, followLinks: false) !=
              FileSystemEntityType.directory) {
            return false;
          }
          final parent = p.dirname(current);
          if (p.equals(parent, current)) return true;
          current = parent;
        }
      } on FileSystemException {
        return false;
      }
    }

    Future<_DirectoryEntries?> children(
      String directory, {
      bool fresh = false,
    }) async {
      if (unavailable.contains(directory)) return null;
      if (entries.containsKey(directory) &&
          (!fresh || confirmed.contains(directory))) {
        return entries[directory];
      }
      if (!await isSafeDirectory(directory)) {
        unavailable.add(directory);
        return null;
      }
      try {
        final listing = await Directory(
          directory,
        ).list(followLinks: false).toList();
        if (!await isSafeDirectory(directory)) {
          unavailable.add(directory);
          return null;
        }
        final result = _DirectoryEntries(listing);
        entries[directory] = result;
        if (fresh) confirmed.add(directory);
        return result;
      } on FileSystemException {
        unavailable.add(directory);
        return null;
      }
    }

    if (await children(root) == null) return null;
    final paths = <String>[];
    var count = 0;
    String? cursor;
    while (true) {
      if (isCancelled?.call() == true) return null;
      final page = await indexedPaths.indexedPathsAfter(cursor).run();
      final songs = page.match((failure) => throw failure, (value) => value);
      for (final songPath in songs) {
        if (isCancelled?.call() == true) return null;
        if (!SupportedAudioFormats.isSupported(songPath)) continue;
        final path = p.normalize(p.absolute(songPath));
        if (!p.isWithin(root, path)) continue;
        final parts = p.split(p.relative(path, from: root));
        var directory = root;
        for (var i = 0; i < parts.length; i++) {
          final listing = await children(directory);
          if (listing == null) break;
          final target = p.join(directory, parts[i]);
          final found = listing.find(target);
          if (found == null) {
            final current = await children(directory, fresh: true);
            if (current != null &&
                current.find(target) == null &&
                await FileSystemEntity.type(target, followLinks: false) ==
                    FileSystemEntityType.notFound &&
                await isSafeDirectory(directory)) {
              count++;
              if (paths.length < 100) paths.add(songPath);
            }
            break;
          }
          // Differently cased entries and links are uncertain. Never descend.
          if (!p.equals(found.path, target) ||
              found is! Directory ||
              i == parts.length - 1) {
            break;
          }
          directory = target;
        }
      }
      if (songs.isNotEmpty) cursor = songs.last;
      if (songs.length < 200) break;
    }
    if (isCancelled?.call() == true) return null;
    return MissingMediaReport(count, List.unmodifiable(paths));
  }
}
