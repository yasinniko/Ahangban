import 'package:app/domain/services/metadata_cleaning_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final service = MetadataCleaningService();

  group('MetadataCleaningService - Section 4 Filename & Tag Parsing Rules', () {
    test('1. Short hyphen and en-dash (Artist - Title / Artist – Title)', () {
      final res1 = service.parseFilename('Ehsan Daryadel - Khodet.mp3');
      expect(res1.cleanedArtist, equals('Ehsan Daryadel'));
      expect(res1.cleanedTitle, equals('Khodet'));

      final res2 = service.parseFilename('Ali Montazeri – Janan.mp3');
      expect(res2.cleanedArtist, equals('Ali Montazeri'));
      expect(res2.cleanedTitle, equals('Janan'));
    });

    test('2. Artist-Title-320(www.site) and Artist_-_Title', () {
      final res1 = service.parseFilename(
        'BehnamBani-FaghatBoro-320(www.Next1.ir).mp3',
      );
      expect(res1.cleanedArtist, equals('BehnamBani'));
      expect(res1.cleanedTitle, equals('FaghatBoro'));

      final res2 = service.parseFilename('01._Evan_Band_-_Alijenab.mp3');
      expect(res2.cleanedArtist, equals('Evan Band'));
      expect(res2.cleanedTitle, equals('Alijenab'));
      expect(res2.trackNumber, equals(1));
    });

    test('3. NN - Title and NN Title (NN must NEVER become artist)', () {
      final res1 = service.parseFilename('03 Ey Del.mp3');
      expect(res1.cleanedArtist, isNull);
      expect(res1.cleanedTitle, equals('Ey Del'));
      expect(res1.trackNumber, equals(3));

      final res2 = service.parseFilename('01 - Title.mp3');
      expect(res2.cleanedArtist, isNull);
      expect(res2.cleanedTitle, equals('Title'));
      expect(res2.trackNumber, equals(1));
    });

    test('4. Without-Me-HALSEY connected hyphen parsing', () {
      final res = service.parseFilename('Without-Me-HALSEY.mp3');
      expect(res.cleanedArtist, equals('HALSEY'));
      expect(res.cleanedTitle, equals('Without Me'));
    });

    test(
      '5. Parentheses/brackets (FT. X & Remix preserved; 1, 320, sites removed)',
      () {
        final text1 = service.cleanText(
          '03 - Arta - Erade Kon (Ft Koorosh & Khashayar SR)',
        );
        expect(text1, equals('Arta - Erade Kon (Ft Koorosh & Khashayar SR)'));

        final text2 = service.cleanText('Hoorosh_Band_-_Mah_Pishooni_(Remix)');
        expect(text2, equals('Hoorosh Band - Mah Pishooni (Remix)'));

        final text3 = service.cleanText('Song (1) (320) [Today.bloghaa.com]');
        expect(text3, equals('Song'));
      },
    );

    test('6. No title ends with dangling hyphens or open brackets', () {
      final text = service.cleanText('BehnamBani-FaghatBoro-');
      expect(text, equals('BehnamBani-FaghatBoro'));
      expect(text.endsWith('-'), isFalse);
    });

    test('7. Purely numeric filenames must remain unchanged', () {
      expect(service.cleanText('5081620'), equals('5081620'));
      expect(service.cleanText('150255706'), equals('150255706'));
      expect(service.cleanText('1394100601'), equals('1394100601'));
      expect(service.cleanText('95043009'), equals('95043009'));
    });

    test(
      '8. Phone numbers and ad handles stripped leaving valid text (Javid & Mehdi Akbari)',
      () {
        final text1 = service.cleanText('0915-822-3426 Javid');
        expect(text1, equals('Javid'));

        final text2 = service.cleanText('@wwwmehdiakbariir');
        expect(text2, equals('mehdiakbariir'));
      },
    );

    test(
      '9. Trailing hyphen track number (Banifateme Shab 18 Ramezan 95-03.mp3)',
      () {
        final res = service.parseFilename(
          'Banifateme Shab 18 Ramezan 95-03.mp3',
        );
        expect(res.trackNumber, equals(3));
        expect(res.cleanedTitle, equals('Banifateme Shab 18 Ramezan 95'));
      },
    );

    test(
      '10. Valid ID3 title preserved when raw artist is ad domain (Banifateme)',
      () {
        final queryInfo = service.buildQueryInfo(
          filePath: 'Banifateme Shab 18 Ramezan 95-03.mp3',
          rawTitle: 'Banifateme',
          rawArtist: 'www.ChadoreKhaki.com',
        );
        expect(queryInfo.cleanedTitle, equals('Banifateme'));
        expect(
          queryInfo.cleanedArtist,
          equals('Banifateme Shab 18 Ramezan 95'),
        );
      },
    );
  });
}
