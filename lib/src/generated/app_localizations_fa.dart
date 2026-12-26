// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Persian (`fa`).
class AppLocalizationsFa extends AppLocalizations {
  AppLocalizationsFa([String locale = 'fa']) : super(locale);

  @override
  String get appTitle => 'FindIt';

  @override
  String get appTagline => 'گم‌شده‌های دانشگاه';

  @override
  String get navBrowse => 'جست‌وجو';

  @override
  String get navMine => 'گزارش‌های من';

  @override
  String get searchHint => 'جست‌وجو در عنوان یا توضیحات…';

  @override
  String get filterAll => 'همه';

  @override
  String get filterLost => 'گمشده';

  @override
  String get filterFound => 'پیدا شده';

  @override
  String get categoryAll => 'همهٔ دسته‌ها';

  @override
  String get categoryWallet => 'کیف و پول';

  @override
  String get categoryDocuments => 'مدارک';

  @override
  String get categoryElectronics => 'الکترونیک';

  @override
  String get categoryKeys => 'کلید';

  @override
  String get categoryClothing => 'لباس';

  @override
  String get categoryOther => 'سایر';

  @override
  String get statusActive => 'فعال';

  @override
  String get statusRecovered => 'بازیابی‌شده';

  @override
  String get typeLost => 'گمشده';

  @override
  String get typeFound => 'پیدا شده';

  @override
  String get newReport => 'گزارش جدید';

  @override
  String get editReport => 'ویرایش گزارش';

  @override
  String get reportDetails => 'جزئیات گزارش';

  @override
  String get fieldTitle => 'عنوان';

  @override
  String get fieldReportType => 'نوع گزارش';

  @override
  String get fieldCategory => 'دسته‌بندی';

  @override
  String get fieldDescription => 'توضیحات';

  @override
  String get fieldLocation => 'مکان';

  @override
  String get fieldDate => 'تاریخ مرتبط';

  @override
  String get fieldImage => 'تصویر (اختیاری)';

  @override
  String get titleHint => 'مثلاً: کیف پول قهوه‌ای';

  @override
  String get descriptionHint => 'جزئیاتی که به شناسایی شیء کمک می‌کند';

  @override
  String get locationHint => 'مثلاً: کتابخانهٔ مرکزی، طبقهٔ دوم';

  @override
  String get save => 'ذخیره';

  @override
  String get cancel => 'لغو';

  @override
  String get delete => 'حذف';

  @override
  String get edit => 'ویرایش';

  @override
  String get markRecovered => 'ثبت بازیابی';

  @override
  String get pickImage => 'انتخاب تصویر';

  @override
  String get removeImage => 'حذف تصویر';

  @override
  String get pickDate => 'انتخاب تاریخ';

  @override
  String get confirmDeleteTitle => 'حذف گزارش؟';

  @override
  String get confirmDeleteMessage =>
      'این گزارش برای همیشه از این دستگاه حذف می‌شود و این عمل قابل بازگشت نیست.';

  @override
  String get emptyReportsTitle => 'هنوز گزارشی وجود ندارد';

  @override
  String get emptyReportsMessage =>
      'اولین گزارش خود را بسازید تا شیء گمشده یا پیدا‌شده را ثبت کنید.';

  @override
  String get emptySearchTitle => 'گزارشی یافت نشد';

  @override
  String get emptySearchMessage =>
      'عبارت جست‌وجو را تغییر دهید یا فیلترها را پاک کنید.';

  @override
  String get clearFilters => 'پاک کردن فیلترها';

  @override
  String get validationTitleRequired => 'عنوان الزامی است.';

  @override
  String get validationTitleMax => 'عنوان نباید بیشتر از ۸۰ نویسه باشد.';

  @override
  String get validationDescriptionMin => 'توضیحات باید دست‌کم ۱۰ نویسه باشد.';

  @override
  String get validationDescriptionMax =>
      'توضیحات نباید بیشتر از ۵۰۰ نویسه باشد.';

  @override
  String get validationLocationRequired => 'مکان الزامی است.';

  @override
  String get validationLocationMax => 'مکان نباید بیشتر از ۱۲۰ نویسه باشد.';

  @override
  String get validationDateFuture => 'تاریخ مرتبط نمی‌تواند در آینده باشد.';

  @override
  String get imageUnavailable => 'انتخاب تصویر روی این پلتفرم در دسترس نیست.';

  @override
  String get reportCreated => 'گزارش ذخیره شد.';

  @override
  String get reportUpdated => 'گزارش به‌روزرسانی شد.';

  @override
  String get reportDeleted => 'گزارش حذف شد.';

  @override
  String get statusRecoveredMessage => 'وضعیت به «بازیابی‌شده» تغییر کرد.';

  @override
  String get myReportsTitle => 'گزارش‌های این دستگاه';

  @override
  String get myReportsNote =>
      'این نسخه احراز هویت ندارد. گزارش‌ها فقط روی همین دستگاه ذخیره می‌شوند و میان کاربران یا دستگاه‌ها همگام‌سازی نمی‌شوند.';

  @override
  String get createdAtLabel => 'ایجاد شده';

  @override
  String get updatedAtLabel => 'آخرین به‌روزرسانی';

  @override
  String get relevantDateLabel => 'تاریخ رویداد';

  @override
  String get languageSwitchTooltip => 'تغییر زبان';

  @override
  String get themeSwitchTooltip => 'تغییر حالت روشن / تاریک';

  @override
  String get errorGeneric => 'خطایی رخ داد. دوباره تلاش کنید.';

  @override
  String get close => 'بستن';
}
