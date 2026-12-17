import 'package:app/domain/entities/app_settings.dart';
import 'package:app/presentation/localization/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'locale preference is backwards compatible and persists through copyWith',
    () {
      expect(AppSettings.defaults.locale, 'system');
      expect(AppSettings.defaults.copyWith(locale: 'fa').locale, 'fa');
      expect(AppLocalizations.normalizeLocale('unknown'), 'system');
    },
  );

  testWidgets(
    'Persian localization produces RTL direction and Persian labels',
    (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          locale: Locale('fa'),
          supportedLocales: [Locale('en'), Locale('fa')],
          localizationsDelegates: [
            AppLocalizationsDelegate(),
            GlobalMaterialLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
          ],
          home: _LocalizedProbe(),
        ),
      );

      expect(find.text('خانه'), findsOneWidget);
      expect(
        Directionality.of(tester.element(find.byType(_LocalizedProbe))),
        TextDirection.rtl,
      );
    },
  );
}

class _LocalizedProbe extends StatelessWidget {
  const _LocalizedProbe();

  @override
  Widget build(BuildContext context) => Text(context.l10n.home);
}
