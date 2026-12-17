// ignore_for_file: prefer_initializing_formals
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:app/core/errors/app_failure.dart';
import 'package:app/core/logging/app_logger.dart';
import 'package:app/domain/dtos/managed_tags.dart';
import 'package:app/domain/dtos/tag_write_request.dart';
import 'package:app/domain/entities/song.dart';
import 'package:app/domain/repositories/i_tag_editor_repository.dart';
import 'package:app/src/rust/api/tag_editor.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';

typedef ReadTagsFn = Future<AudioTags> Function({required String path});
typedef WriteTagsFn =
    Future<String> Function({required String path, required AudioTags tags});
typedef MoveFileFn =
    Future<String> Function({
      required String sourcePath,
      required String destinationPath,
    });

@LazySingleton(as: ITagEditorRepository)
class RustTagEditorRepository
    implements ITagEditorRepository, ManagedTagRepository {
  RustTagEditorRepository(this._logger)
    : _readTags = readAudioTags,
      _writeTags = writeAudioTagsAtomic,
      _moveFile = moveFileAtomic;

  RustTagEditorRepository.forTesting(
    this._logger, {
    required ReadTagsFn readTags,
    required WriteTagsFn writeTags,
    required MoveFileFn moveFile,
  }) : _readTags = readTags,
       _writeTags = writeTags,
       _moveFile = moveFile;

  final AppLogger _logger;
  final ReadTagsFn _readTags;
  final WriteTagsFn _writeTags;
  final MoveFileFn _moveFile;
  final Uuid _uuid = const Uuid();

  @override
  AppTask<ManagedTags> readManagedTags(String filePath) {
    return TaskEither.tryCatch(() async {
      final isSidecar = p.extension(filePath).toLowerCase() != '.mp3';
      final sidecar = File('$filePath.musesync.tags.json');
      if (isSidecar) await _checkSidecarType(sidecar);
      String? sidecarData;
      if (isSidecar && await sidecar.exists()) {
        final bytes = BytesBuilder(copy: false);
        await for (final chunk in sidecar.openRead(
          0,
          ManagedTags.maxSidecarBytes + 1,
        )) {
          bytes.add(chunk);
          if (bytes.length > ManagedTags.maxSidecarBytes) {
            throw const ValidationFailure('Tag sidecar exceeds snapshot limit');
          }
        }
        sidecarData = base64Encode(bytes.takeBytes());
      }
      final tags = await _readTags(path: filePath);
      return ManagedTags(
        isSidecar: isSidecar,
        sidecarData: sidecarData,
        title: isSidecar && sidecarData == null ? null : tags.title,
        artistName: tags.artist,
        albumTitle: tags.album,
        year: tags.year,
        trackNumber: tags.track,
        genre: tags.genre,
      );
    }, _mapIoError);
  }

  @override
  AppTask<Song> restoreManagedTags({
    required String songId,
    required String filePath,
    required ManagedTags tags,
  }) {
    return TaskEither.tryCatch(() async {
      if (p.extension(filePath).toLowerCase() != '.mp3') {
        if (!tags.isSidecar) {
          throw const ValidationFailure(
            'Sidecar restoration requires a sidecar snapshot',
          );
        }
        final sidecar = File('$filePath.musesync.tags.json');
        await _checkSidecarType(sidecar);
        final data = tags.sidecarData;
        final bytes = data == null ? null : ManagedTags.decodeSidecar(data);
        // The type and content checks cannot pin the file against concurrent
        // changes between inspection and deletion or replacement.
        if (bytes == null) {
          if (await sidecar.exists()) await sidecar.delete();
        } else {
          final staged = File('${sidecar.path}.${_uuid.v4()}.tmp');
          await staged.create(exclusive: true);
          try {
            await staged.writeAsBytes(bytes, flush: true);
            await staged.rename(sidecar.path);
          } finally {
            if (await staged.exists()) await staged.delete();
          }
        }
        return Song(
          id: songId,
          filePath: filePath,
          title: tags.title ?? p.basenameWithoutExtension(filePath),
          artistName: tags.artistName,
          albumTitle: tags.albumTitle,
          year: tags.year,
          trackNumber: tags.trackNumber,
          genre: tags.genre,
        );
      }
      final raw = AudioTags(
        title: tags.title,
        artist: tags.artistName,
        album: tags.albumTitle,
        year: tags.year,
        track: tags.trackNumber,
        genre: tags.genre,
      );
      final writtenPath = await _writeTags(path: filePath, tags: raw);
      return _toSong(filePath: writtenPath, tags: raw, songId: songId);
    }, _mapIoError);
  }

  Future<void> _checkSidecarType(File file) async {
    final type = await FileSystemEntity.type(file.path, followLinks: false);
    if (type != FileSystemEntityType.file &&
        type != FileSystemEntityType.notFound) {
      throw const ConflictFailure('Tag sidecar must be a regular file');
    }
  }

  @override
  AppTask<Song> readTags(String filePath) {
    return TaskEither.tryCatch(() async {
      final tags = await _readTags(path: filePath);
      return _toSong(filePath: filePath, tags: tags);
    }, _mapIoError);
  }

  @override
  AppTask<Song> writeTags(TagWriteRequest request) {
    return TaskEither.tryCatch(() async {
      final existing = await _readTags(path: request.filePath);
      final merged = AudioTags(
        title: request.title ?? existing.title,
        artist: request.artistName ?? existing.artist,
        album: request.albumTitle ?? existing.album,
        year: request.year ?? existing.year,
        track: request.trackNumber ?? existing.track,
        genre: request.genre ?? existing.genre,
      );

      final stopwatch = Stopwatch()..start();
      final writtenPath = await _writeTags(
        path: request.filePath,
        tags: merged,
      );
      stopwatch.stop();
      _logger.performance(
        'Atomic tag write: $writtenPath',
        duration: stopwatch.elapsed,
      );

      return _toSong(
        filePath: writtenPath,
        tags: merged,
        songId: request.songId,
      );
    }, _mapIoError);
  }

  @override
  AppTask<String> moveFile({
    required String sourcePath,
    required String destinationPath,
  }) {
    return TaskEither.tryCatch(() async {
      final stopwatch = Stopwatch()..start();
      final result = await _moveFile(
        sourcePath: sourcePath,
        destinationPath: destinationPath,
      );
      stopwatch.stop();
      _logger.performance(
        'Atomic move: $sourcePath -> $result',
        duration: stopwatch.elapsed,
      );
      return result;
    }, _mapIoError);
  }

  Song _toSong({
    required String filePath,
    required AudioTags tags,
    String? songId,
  }) {
    return Song(
      id: songId ?? _uuid.v4(),
      filePath: filePath,
      title: tags.title?.isNotEmpty == true
          ? tags.title!
          : p.basenameWithoutExtension(filePath),
      artistName: tags.artist,
      albumTitle: tags.album,
      year: tags.year,
      trackNumber: tags.track,
      genre: tags.genre,
    );
  }

  AppFailure _mapIoError(Object error, StackTrace stackTrace) {
    if (error is AppFailure) {
      return error;
    }
    if (error is PathAccessException || error is FileSystemException) {
      return InfrastructureFailure(
        'File permission or I/O error in tag editor',
        cause: error,
      );
    }
    final message = error.toString();
    if (message.contains('permission') ||
        message.contains('Access is denied') ||
        message.contains('denied')) {
      return InfrastructureFailure(
        'File permission denied while editing tags',
        cause: error,
      );
    }
    return InfrastructureFailure('Tag editor operation failed', cause: error);
  }
}
