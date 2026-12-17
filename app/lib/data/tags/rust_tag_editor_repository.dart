// ignore_for_file: prefer_initializing_formals
import 'dart:io';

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
      if (p.extension(filePath).toLowerCase() != '.mp3') {
        throw const UnimplementedFailure(
          'Exact managed tag snapshots currently require MP3 files',
        );
      }
      final tags = await _readTags(path: filePath);
      return ManagedTags(
        title: tags.title,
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
        throw const UnimplementedFailure(
          'Exact managed tag restoration currently requires MP3 files',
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
