import 'package:app/presentation/theme/app_theme.dart';
import 'package:app/presentation/localization/app_localizations.dart';
import 'package:app/presentation/providers/settings_providers.dart';
import 'package:app/router/app_router.dart';
import 'package:dynamic_color/dynamic_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Root application widget.
///
/// Presentation only: no business logic.
class MuseSyncApp extends ConsumerWidget {
  const MuseSyncApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final localePreference = ref.watch(localeProvider);

    return DynamicColorBuilder(
      builder: (lightDynamic, darkDynamic) {
        return MaterialApp.router(
          title: 'Ahangban',
          debugShowCheckedModeBanner: false,
          routerConfig: appRouter,
          locale: localePreference == 'system'
              ? null
              : Locale(localePreference),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizationsDelegate(),
            GlobalMaterialLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
          ],
          themeMode: themeMode,
          theme: buildMuseSyncTheme(
            brightness: Brightness.light,
            dynamicScheme: lightDynamic,
          ),
          darkTheme: buildMuseSyncTheme(
            brightness: Brightness.dark,
            dynamicScheme: darkDynamic,
          ),
        );
      },
    );
  }
}
