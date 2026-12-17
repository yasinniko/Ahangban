import 'package:app/core/errors/app_failure.dart';
import 'package:app/domain/dtos/song_naming_context.dart';
import 'package:fpdart/fpdart.dart';

/// Template-based file naming (`%artist% - %title%`, etc.).
class RenameTemplateEngine {
  static const supportedTokens = <String>{
    '%artist%',
    '%album%',
    '%title%',
    '%track%',
    '%year%',
    '%genre%',
  };

  static final _invalid = RegExp(r'[<>:"/\\|?*\x00-\x1F]');
  static final _reserved = RegExp(
    r'^(CON|PRN|AUX|NUL|COM[1-9¹²³]|LPT[1-9¹²³]) *($|\.)',
    caseSensitive: false,
  );

  const RenameTemplateEngine();

  /// Renders [template] using [context]. Returns basename without directory.
  AppResult<String> render({
    required String template,
    required SongNamingContext context,
  }) {
    if (template.trim().isEmpty) {
      return const Left(ValidationFailure('Rename template cannot be empty'));
    }

    final song = context.song;
    final artist = _sanitize(
      context.artistName ?? song.artistName ?? 'Unknown Artist',
    );
    final album = _sanitize(
      context.albumTitle ?? song.albumTitle ?? 'Unknown Album',
    );
    final title = _sanitize(song.title.isEmpty ? 'Unknown Title' : song.title);
    final track = song.trackNumber?.toString().padLeft(2, '0') ?? '00';
    final year = song.year?.toString() ?? '';
    final genre = _sanitize(song.genre ?? '');

    var rendered = template
        .replaceAll('%artist%', artist)
        .replaceAll('%album%', album)
        .replaceAll('%title%', title)
        .replaceAll('%track%', track)
        .replaceAll('%year%', year)
        .replaceAll('%genre%', genre);

    rendered = rendered.trim();
    if (rendered.isEmpty) {
      return const Left(
        ValidationFailure('Rename template rendered to an empty name'),
      );
    }

    // Collapse accidental whitespace and strip trailing dots/spaces (Windows).
    rendered = rendered.replaceAll(RegExp(r'\s+'), ' ');
    rendered = rendered.replaceAll(RegExp(r'[. ]+$'), '');

    if (rendered.isEmpty ||
        _invalid.hasMatch(rendered) ||
        _reserved.hasMatch(rendered)) {
      return const Left(
        ValidationFailure('Rename template rendered an invalid filename'),
      );
    }
    final ext = context.extension.startsWith('.')
        ? context.extension
        : (context.extension.isEmpty ? '' : '.${context.extension}');

    if (ext.isNotEmpty && !rendered.toLowerCase().endsWith(ext.toLowerCase())) {
      rendered = '$rendered$ext';
    }

    return Right(rendered);
  }

  /// Removes path separators and reserved Windows characters.
  String _sanitize(String value) {
    return value
        .replaceAll(RegExp(r'[<>:"/\\|?*\x00-\x1F]'), '_')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }
}
