import 'package:injectable/injectable.dart';
import 'package:path/path.dart' as p;

/// Configuration for ad, domain, and quality token cleaning.
@lazySingleton
class MetadataCleaningConfig {
  const MetadataCleaningConfig({
    this.adDomains = const [
      'today.bloghaa.com',
      'bloghaa.com',
      'iromusic',
      'upmusic',
      'musictarin',
      'mahanmusic.net',
      'mahurmusic.com',
      'muzmo_ru',
      'muzofan.net',
      'next1.ir',
      'rasekhoon.net',
      'baradmusic.ir',
      'ashnamusic.ir',
      'gratomic.com',
      'musicgeek.ir',
      'setbeat.com',
      'uzimusic.ru',
      'myringtone.ir',
      'ahang-baran.ir',
      'musicfars.ir',
      'turkey_mosic',
      'fakequiz',
      'chadorekhaki.com',
    ],
    this.adWords = const [
      'iromusic',
      'upmusic',
      'musictarin',
      'mahanmusic',
      'mahurmusic',
      'next1',
      'bloghaa',
      'download',
      'maddahionlin',
      'yeknet',
      'mp3indir',
      'mp3indirdur',
      'mp3indirco',
      'chadorekhaki',
    ],
    this.qualityTokens = const [
      '320',
      '128',
      '256',
      '160',
      '160k',
      'high',
      'original mix',
      'tik tok remix',
      'lyric video',
    ],
  });

  final List<String> adDomains;
  final List<String> adWords;
  final List<String> qualityTokens;
}

/// Structured outcome of metadata tag and filename evaluation.
class ParsedSongInfo {
  const ParsedSongInfo({
    this.cleanedTitle,
    this.cleanedArtist,
    this.trackNumber,
    this.isTagSuspicious = false,
    this.rawTitle,
    this.rawArtist,
    this.source = 'tag',
  });

  final String? cleanedTitle;
  final String? cleanedArtist;
  final int? trackNumber;
  final bool isTagSuspicious;
  final String? rawTitle;
  final String? rawArtist;
  final String source; // 'tag' or 'filename'
}

/// Domain service for input cleaning and query construction.
@lazySingleton
class MetadataCleaningService {
  MetadataCleaningService({MetadataCleaningConfig? config})
    : config = config ?? const MetadataCleaningConfig();

  final MetadataCleaningConfig config;

  /// Cleans text for query building without altering original database tags.
  String cleanText(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return '';

    // RULE A: Purely numeric inputs must remain UNCHANGED
    if (RegExp(r'^\d+$').hasMatch(trimmed)) {
      return trimmed;
    }

    var result = trimmed;

    // Remove ~ symbol
    result = result.replaceAll('~', '');

    // Remove phone numbers e.g. 0915-822-3426 or 09121234567
    result = result.replaceAll(
      RegExp(r'\b\d{3,5}[\.\-_]\d{3,4}[\.\-_]\d{3,4}\b|\b09\d{9}\b'),
      '',
    );

    // Remove quality/ad tags in parentheses/brackets e.g. (320), [320], (Today.bloghaa.com)
    result = result.replaceAll(
      RegExp(
        r'[\(\[\{][^\)\]\}]*(\b\d{1,3}\b|bloghaa|iromusic|upmusic|musictarin|mahanmusic|chadorekhaki|320|128|256|160|HIGH|www\.|http|\.com|\.ir|\.net|\.ru)[^\)\]\}]*[\)\]\}]',
        caseSensitive: false,
      ),
      '',
    );

    // Strip web domains (e.g. Today.bloghaa.com, Ahang-baran.ir, mahanmusic.net, www.ChadoreKhaki.com)
    result = result.replaceAll(
      RegExp(
        r'(https?://)?(www\.)?[a-zA-Z0-9\-_]+\.(com|net|ir|ru|org|co|io)',
        caseSensitive: false,
      ),
      '',
    );

    // Remove standalone @channel_name handles & www prefix
    result = result.replaceAll('@', '');
    result = result.replaceAll(RegExp(r'\bwww', caseSensitive: false), '');

    // Replace redundant _-_ with " - " and lone underscores with spaces
    result = result.replaceAll('_-_', ' - ');
    result = result.replaceAll('_', ' ');

    // Remove quality numbers like 320, 128
    result = result.replaceAll(
      RegExp(r'\b(320|128|256|160|160k)\b', caseSensitive: false),
      '',
    );

    // Remove configured ad words
    for (final ad in config.adWords) {
      result = result.replaceAll(
        RegExp('\\b${RegExp.escape(ad)}\\b', caseSensitive: false),
        '',
      );
    }
    for (final domain in config.adDomains) {
      result = result.replaceAll(
        RegExp(RegExp.escape(domain), caseSensitive: false),
        '',
      );
    }

    // Remove leading track numbers ONLY IF remaining text is not empty and NOT purely numeric
    final candidateWithoutTrack = result.replaceFirst(
      RegExp(r'^\s*\d{1,4}\s*[\.\-_]\s*'),
      '',
    );
    final candidate2 = candidateWithoutTrack.replaceFirst(
      RegExp(r'^\s*\d{1,3}\s+'),
      '',
    );
    if (candidate2.trim().isNotEmpty &&
        !RegExp(r'^\d+$').hasMatch(candidate2.trim())) {
      result = candidate2;
    }

    // Remove empty brackets
    result = result.replaceAll(RegExp(r'[\(\[\{]\s*[\)\]\}]'), '');

    // Trim dangling hyphens, en-dashes, em-dashes, or open brackets from end and start
    result = result.replaceAll(RegExp(r'[\s\-–—\(\[\{]+$'), '');
    result = result.replaceAll(RegExp(r'^\s*[\-–—\)\\]\s*'), '');

    // Collapse whitespace
    result = result.replaceAll(RegExp(r'\s+'), ' ').trim();

    return result.isEmpty ? trimmed : result;
  }

  /// Checks if a tag title or artist string contains suspicious ad patterns.
  bool isSuspicious(String? value) {
    if (value == null || value.trim().isEmpty) return true;
    final lower = value.toLowerCase();

    if (lower.contains('@') ||
        lower.contains('http') ||
        lower.contains('www.') ||
        lower.contains('.com') ||
        lower.contains('.ir') ||
        lower.contains('.net') ||
        lower.contains('bloghaa') ||
        lower.contains('iromusic') ||
        lower.contains('upmusic') ||
        lower.contains('musictarin') ||
        lower.contains('mahanmusic') ||
        lower.contains('chadorekhaki')) {
      return true;
    }

    for (final ad in config.adWords) {
      if (lower.contains(ad.toLowerCase())) return true;
    }
    return false;
  }

  /// Parses filename for structured patterns:
  /// - "NN. Artist - Title" / "Artist - Title"
  /// - "Title - NN"
  /// - "NN Title" / "Title"
  /// - "Without-Me-HALSEY"
  ParsedSongInfo parseFilename(String filePath) {
    var basename = p.basenameWithoutExtension(filePath);

    // 1. Check trailing track number e.g. "Banifateme Shab 18 Ramezan 95-03"
    int? trackNumber;
    final trailingTrackMatch = RegExp(
      r'\s*[\-–—]\s*(\d{1,3})$',
    ).firstMatch(basename);
    if (trailingTrackMatch != null) {
      trackNumber = int.tryParse(trailingTrackMatch.group(1)!);
      basename = basename.substring(0, trailingTrackMatch.start).trim();
    }

    // 2. Extract leading track number e.g. "01.", "02. ", "03 - ", "16 - "
    if (trackNumber == null) {
      final trackMatch = RegExp(
        r'^\s*(\d{1,3})\s*[\.\-_]*\s*',
      ).firstMatch(basename);
      if (trackMatch != null) {
        trackNumber = int.tryParse(trackMatch.group(1)!);
      }
    }

    // Strip leading track number if remaining text is not purely numeric
    var textNoTrack = basename.replaceFirst(
      RegExp(r'^\s*\d{1,3}\s*[\.\-_]*\s*'),
      '',
    );
    if (textNoTrack.trim().isEmpty ||
        RegExp(r'^\d+$').hasMatch(textNoTrack.trim())) {
      textNoTrack = basename;
    }

    final cleanedFull = cleanText(textNoTrack);

    // Connected hyphenated names e.g. "Without-Me-HALSEY"
    if (cleanedFull.contains('-') &&
        !cleanedFull.contains(' - ') &&
        !cleanedFull.contains(' – ')) {
      final parts = cleanedFull
          .split('-')
          .map(cleanText)
          .where((s) => s.isNotEmpty)
          .toList();

      if (parts.length >= 3) {
        final artist = parts.last.trim();
        final title = parts.sublist(0, parts.length - 1).join(' ').trim();
        return ParsedSongInfo(
          cleanedTitle: title,
          cleanedArtist: artist,
          trackNumber: trackNumber,
          isTagSuspicious: false,
          source: 'filename',
        );
      } else if (parts.length == 2) {
        final artist = parts.first.trim();
        final title = parts.last.trim();
        return ParsedSongInfo(
          cleanedTitle: title,
          cleanedArtist: artist,
          trackNumber: trackNumber,
          isTagSuspicious: false,
          source: 'filename',
        );
      }
    }

    final dashRegex = RegExp(r'\s*[\-–—]\s*');
    if (dashRegex.hasMatch(cleanedFull)) {
      final parts = cleanedFull.split(dashRegex);
      if (parts.length >= 2) {
        final artistCandidate = parts.first.trim();
        final titleCandidate = parts.sublist(1).join(' - ').trim();

        if (RegExp(r'^\d+$').hasMatch(artistCandidate)) {
          return ParsedSongInfo(
            cleanedTitle: titleCandidate.isNotEmpty
                ? titleCandidate
                : cleanedFull,
            cleanedArtist: null,
            trackNumber: trackNumber ?? int.tryParse(artistCandidate),
            isTagSuspicious: false,
            source: 'filename',
          );
        }

        return ParsedSongInfo(
          cleanedTitle: titleCandidate.isNotEmpty ? titleCandidate : null,
          cleanedArtist: artistCandidate.isNotEmpty ? artistCandidate : null,
          trackNumber: trackNumber,
          isTagSuspicious: false,
          source: 'filename',
        );
      }
    }

    return ParsedSongInfo(
      cleanedTitle: cleanedFull.isNotEmpty ? cleanedFull : null,
      cleanedArtist: null,
      trackNumber: trackNumber,
      isTagSuspicious: false,
      source: 'filename',
    );
  }

  /// Evaluates tags and filename to build clean query info for search.
  ParsedSongInfo buildQueryInfo({
    required String filePath,
    String? rawTitle,
    String? rawArtist,
  }) {
    var cleanRawTitle = rawTitle?.replaceAll(
      RegExp(r'\.(mp3|wav|flac|m4a|ogg|aac|wma)$', caseSensitive: false),
      '',
    );
    final titleSuspicious = isSuspicious(cleanRawTitle);
    final artistSuspicious = isSuspicious(rawArtist);

    final dashRegex = RegExp(r'[\-–—]');
    final titleHasDash =
        cleanRawTitle != null && dashRegex.hasMatch(cleanRawTitle);

    final fromFilename = parseFilename(filePath);

    // If ID3 title is valid (not suspicious e.g. "Banifateme"), prefer ID3 title
    if (!titleSuspicious &&
        cleanRawTitle != null &&
        cleanRawTitle.trim().isNotEmpty &&
        !titleHasDash) {
      final cleanedTitle = cleanText(cleanRawTitle);
      final cleanedArtist = !artistSuspicious && rawArtist != null
          ? cleanText(rawArtist)
          : (fromFilename.cleanedTitle ?? fromFilename.cleanedArtist);

      return ParsedSongInfo(
        cleanedTitle: cleanedTitle,
        cleanedArtist: cleanedArtist,
        trackNumber: fromFilename.trackNumber,
        isTagSuspicious: false,
        rawTitle: rawTitle,
        rawArtist: rawArtist,
        source: 'tag',
      );
    }

    return ParsedSongInfo(
      cleanedTitle: fromFilename.cleanedTitle,
      cleanedArtist:
          fromFilename.cleanedArtist ??
          (!artistSuspicious && rawArtist != null
              ? cleanText(rawArtist)
              : null),
      trackNumber: fromFilename.trackNumber,
      isTagSuspicious: titleSuspicious || artistSuspicious,
      rawTitle: rawTitle,
      rawArtist: rawArtist,
      source: 'filename',
    );
  }
}
