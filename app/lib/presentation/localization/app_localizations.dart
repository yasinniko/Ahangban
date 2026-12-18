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

  // Dashboard and operations queue copy. Keep these centralized so both
  // desktop and compact layouts use the same terminology.
  String get dashboard => isPersian ? 'داشبورد' : 'Dashboard';
  String get dashboardDescription => isPersian
      ? 'سلامت کتابخانه و فعالیت صف عملیات در یک نگاه.'
      : 'Library health and queue activity at a glance.';
  String get quickLinks => isPersian ? 'دسترسی سریع' : 'Quick links';
  String get totalSongs => isPersian ? 'تعداد آهنگ‌ها' : 'Total Songs';
  String get missingTags => isPersian ? 'برچسب‌های ناقص' : 'Missing Tags';
  String get corruptedFiles => isPersian ? 'فایل‌های خراب' : 'Corrupted Files';
  String get duplicateGroups =>
      isPersian ? 'گروه‌های تکراری' : 'Duplicate Groups';
  String get pendingJobs => isPersian ? 'عملیات در انتظار' : 'Pending Jobs';
  String get activeJobs => isPersian ? 'عملیات فعال' : 'Active Jobs';
  String jobsSummary(int completed, int failed) => isPersian
      ? '$completed تکمیل‌شده · $failed ناموفق'
      : '$completed done · $failed failed';
  String failedToLoadStats(Object error) => isPersian
      ? 'بارگذاری آمار ناموفق بود: $error'
      : 'Failed to load stats: $error';
  String get undoReady => isPersian ? 'آماده بازگردانی' : 'UNDO READY';
  String get organizationHistory =>
      isPersian ? 'تاریخچه سازمان‌دهی' : 'ORGANIZATION HISTORY';
  String get noJobsYet => isPersian
      ? 'هنوز عملیاتی وجود ندارد. برای افزودن کار، یک کتابخانه را اسکن کنید.'
      : 'No jobs yet. Scan a library to enqueue work.';
  String jobStatus(String status) => isPersian
      ? <String, String>{
              'pending': 'در انتظار',
              'running': 'در حال اجرا',
              'paused': 'متوقف‌شده',
              'failed': 'ناموفق',
              'completed': 'تکمیل‌شده',
              'cancelled': 'لغوشده',
            }[status] ??
            status
      : status.toUpperCase();
  String jobType(String type) => isPersian
      ? <String, String>{
              'libraryScan': 'اسکن کتابخانه',
              'metadataEnrichment': 'تکمیل فراداده',
              'fingerprintGeneration': 'ساخت اثر انگشت',
              'artworkFetch': 'دریافت تصویر',
              'tagWrite': 'نوشتن برچسب',
              'audioParse': 'تحلیل صوت',
              'fileOrganize': 'سازمان‌دهی فایل',
              'undo': 'بازگردانی',
            }[type] ??
            type
      : type;
  String get undo => isPersian ? 'بازگردانی' : 'Undo';
  String get pause => isPersian ? 'توقف' : 'Pause';
  String get resume => isPersian ? 'ادامه' : 'Resume';
  String get cancel => isPersian ? 'لغو' : 'Cancel';

  String missingFiles(int count) => isPersian
      ? 'فایل‌های پیدا نشده در مسیر بررسی‌شده: $count'
      : 'Missing files in checked paths: $count';
  String get recordsRetained =>
      isPersian ? 'رکوردها در کتابخانه نگه داشته شده‌اند.' : 'Library records have been retained.';
  String get firstPathsOnly =>
      isPersian ? 'فقط ۱۰۰ مسیر نخست نمایش داده می‌شود.' : 'Only the first 100 paths are shown.';
  String get recoveryCenter => isPersian ? 'مرکز بازیابی' : 'Recovery Center';
  String get recoveryDescription => isPersian
      ? 'عملیات فایل ثبت‌شده و ناتمام را بررسی کنید. بررسی هیچ تغییری ایجاد نمی‌کند.'
      : 'Review recorded unfinished file operations. Inspection makes no changes.';
  String get recoveryEmpty => isPersian
      ? 'عملیات فایل ناتمامی ثبت نشده است.'
      : 'No unfinished file operations are recorded.';
  String get recoveryLoadError => isPersian
      ? 'بارگذاری عملیات ناتمام ممکن نشد.'
      : 'Could not load interrupted operations.';
  String get recoveryInspectError =>
      isPersian ? 'بررسی مسیرها ممکن نشد.' : 'Could not inspect the paths.';
  String get inspectOperation =>
      isPersian ? 'بررسی عملیات' : 'Inspect operation';
  String get refresh => isPersian ? 'تازه‌سازی' : 'Refresh';
  String get recordedPhase => isPersian ? 'مرحله ثبت‌شده' : 'Recorded phase';
  String get observedPaths =>
      isPersian ? 'مسیرهای مشاهده‌شده' : 'Observed paths';
  String get noObservedPaths =>
      isPersian ? 'مسیر ثبت نشده است.' : 'No paths recorded.';
  String get entityKind => isPersian ? 'نوع' : 'Kind';
  String get unavailableDigest => isPersian ? 'در دسترس نیست' : 'Unavailable';
  String get unknownPhase => isPersian ? 'نامشخص' : 'Unknown';
  String operationPhase(String phase) => isPersian
      ? <String, String>{
              'prepared': 'آماده‌شده',
              'executing': 'در حال اجرا',
              'fileCommitted': 'ثبت فایل',
              'databaseCommitted': 'ثبت پایگاه داده',
              'completed': 'تکمیل‌شده',
            }[phase] ??
            phase
      : phase;
  String fileKind(String kind) => isPersian
      ? <String, String>{
              'file': 'فایل',
              'directory': 'پوشه',
              'link': 'پیوند',
              'notFound': 'یافت نشد',
              'pipe': 'لوله',
              'unixDomainSock': 'سوکت',
            }[kind] ??
            kind
      : kind;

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
