import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Small, dependency-free localization surface shared by the shell and pages.
/// Keeping the API stable lets feature pages adopt translations incrementally.
class AppLocalizations {
  const AppLocalizations(this.locale);

  final Locale locale;
  bool get isPersian => locale.languageCode == 'fa';

  static AppLocalizations of(BuildContext context) =>
      Localizations.of<AppLocalizations>(context, AppLocalizations) ??
      const AppLocalizations(Locale('en'));

  String get appName => isPersian ? 'آهنگ‌بان' : 'Ahangban';
  String get home => isPersian ? 'خانه' : 'Home';
  String get jobs => isPersian ? 'صف عملیات' : 'Jobs';
  String get library => isPersian ? 'کتابخانه' : 'Library';
  String get organize => isPersian ? 'سازمان‌دهی' : 'Organize';
  String get integrity => isPersian ? 'یکپارچگی' : 'Integrity';
  String get settings => isPersian ? 'تنظیمات' : 'Settings';
  String get history => isPersian ? 'تاریخچه و گزارش‌ها' : 'History & Logs';
  String get toggleTheme => isPersian ? 'تغییر پوسته' : 'Toggle theme';
  String get language => isPersian ? 'زبان' : 'Language';
  String get systemLanguage => isPersian ? 'زبان سیستم' : 'System';
  String get english => isPersian ? 'انگلیسی' : 'English';
  String get persian => isPersian ? 'فارسی' : 'Persian';
  String get appearance => isPersian ? 'ظاهر' : 'Appearance';

  static const supportedLocales = [Locale('en'), Locale('fa')];

  static String normalizeLocale(String value) =>
      value == 'en' || value == 'fa' ? value : 'system';
}

class AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const AppLocalizationsDelegate();
  @override
  bool isSupported(Locale locale) => AppLocalizations.supportedLocales.any(
    (l) => l.languageCode == locale.languageCode,
  );
  @override
  Future<AppLocalizations> load(Locale locale) =>
      SynchronousFuture(AppLocalizations(locale));
  @override
  bool shouldReload(AppLocalizationsDelegate old) => false;
}

extension AppLocalizationsContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}
