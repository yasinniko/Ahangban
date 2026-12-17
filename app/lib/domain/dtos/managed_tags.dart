import 'dart:convert';

import '../entities/song.dart';
import 'tag_write_request.dart';

/// The managed tag values as read from the file, including absent values.
class ManagedTags {
  const ManagedTags({
    this.title,
    this.artistName,
    this.albumTitle,
    this.year,
    this.trackNumber,
    this.genre,
    this.isSidecar = false,
    this.sidecarData,
  });

  final String? title;
  final String? artistName;
  final String? albumTitle;
  final int? year;
  final int? trackNumber;
  final String? genre;
  final bool isSidecar;
  final String? sidecarData;

  factory ManagedTags.fromSong(Song song) => ManagedTags(
    title: song.title,
    artistName: song.artistName,
    albumTitle: song.albumTitle,
    year: song.year,
    trackNumber: song.trackNumber,
    genre: song.genre,
  );

  ManagedTags withChanges(TagWriteRequest request) => ManagedTags(
    title: request.title ?? title,
    artistName: request.artistName ?? artistName,
    albumTitle: request.albumTitle ?? albumTitle,
    year: request.year ?? year,
    trackNumber: request.trackNumber ?? trackNumber,
    genre: request.genre ?? genre,
  );

  String toJson() => jsonEncode({
    '_version': 2,
    if (isSidecar) '_sidecar': sidecarData,
    'title': title,
    'artistName': artistName,
    'albumTitle': albumTitle,
    'year': year?.toString(),
    'trackNumber': trackNumber?.toString(),
    'genre': genre,
  });

  /// Keep sidecar snapshots small enough for durable job and journal payloads.
  static const maxSidecarBytes = 256 * 1024;

  static List<int> decodeSidecar(String data) {
    if (data.length > ((maxSidecarBytes + 2) ~/ 3) * 4) {
      throw const FormatException('Tag sidecar exceeds snapshot limit');
    }
    final bytes = base64Decode(data);
    if (bytes.length > maxSidecarBytes) {
      throw const FormatException('Tag sidecar exceeds snapshot limit');
    }
    return bytes;
  }

  static bool isCurrentSnapshot(String json) {
    try {
      final value = jsonDecode(json);
      return value is Map<String, dynamic> && value['_version'] == 2;
    } on FormatException {
      return false;
    }
  }

  /// Older snapshots used empty strings for absent values.
  static ManagedTags? tryFromJson(String json) {
    try {
      final value = jsonDecode(json);
      if (value is! Map<String, dynamic> ||
          ![
            'title',
            'artistName',
            'albumTitle',
            'year',
            'trackNumber',
            'genre',
          ].every(value.containsKey)) {
        return null;
      }
      String? readString(String key) {
        final field = value[key];
        if (field == null || field is String) return field as String?;
        throw const FormatException('Invalid tag value');
      }

      int? readNumber(String key) {
        final field = value[key];
        if (field == null || field == '') return null;
        final number = int.tryParse(field.toString());
        if (number == null) throw const FormatException('Invalid tag number');
        return number;
      }

      // Legacy snapshots encoded absent values as empty strings. The old
      // format cannot distinguish them from explicitly empty text.
      final legacy = value['_version'] != 2;
      String? readText(String key) {
        final field = readString(key);
        return legacy && field == '' ? null : field;
      }

      final sidecarData = value['_sidecar'] == null
          ? null
          : readString('_sidecar');
      if (sidecarData != null) decodeSidecar(sidecarData);
      return ManagedTags(
        isSidecar: value.containsKey('_sidecar'),
        sidecarData: sidecarData,
        title: readText('title'),
        artistName: readText('artistName'),
        albumTitle: readText('albumTitle'),
        year: readNumber('year'),
        trackNumber: readNumber('trackNumber'),
        genre: readText('genre'),
      );
    } on FormatException {
      return null;
    }
  }
}
