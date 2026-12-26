import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_fa.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('fa'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'FindIt'**
  String get appTitle;

  /// No description provided for @appTagline.
  ///
  /// In en, this message translates to:
  /// **'University lost & found'**
  String get appTagline;

  /// No description provided for @navBrowse.
  ///
  /// In en, this message translates to:
  /// **'Browse'**
  String get navBrowse;

  /// No description provided for @navMine.
  ///
  /// In en, this message translates to:
  /// **'My reports'**
  String get navMine;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search title or description…'**
  String get searchHint;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @filterLost.
  ///
  /// In en, this message translates to:
  /// **'Lost'**
  String get filterLost;

  /// No description provided for @filterFound.
  ///
  /// In en, this message translates to:
  /// **'Found'**
  String get filterFound;

  /// No description provided for @categoryAll.
  ///
  /// In en, this message translates to:
  /// **'All categories'**
  String get categoryAll;

  /// No description provided for @categoryWallet.
  ///
  /// In en, this message translates to:
  /// **'Wallet & money'**
  String get categoryWallet;

  /// No description provided for @categoryDocuments.
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get categoryDocuments;

  /// No description provided for @categoryElectronics.
  ///
  /// In en, this message translates to:
  /// **'Electronics'**
  String get categoryElectronics;

  /// No description provided for @categoryKeys.
  ///
  /// In en, this message translates to:
  /// **'Keys'**
  String get categoryKeys;

  /// No description provided for @categoryClothing.
  ///
  /// In en, this message translates to:
  /// **'Clothing'**
  String get categoryClothing;

  /// No description provided for @categoryOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get categoryOther;

  /// No description provided for @statusActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get statusActive;

  /// No description provided for @statusRecovered.
  ///
  /// In en, this message translates to:
  /// **'Recovered'**
  String get statusRecovered;

  /// No description provided for @typeLost.
  ///
  /// In en, this message translates to:
  /// **'Lost'**
  String get typeLost;

  /// No description provided for @typeFound.
  ///
  /// In en, this message translates to:
  /// **'Found'**
  String get typeFound;

  /// No description provided for @newReport.
  ///
  /// In en, this message translates to:
  /// **'New report'**
  String get newReport;

  /// No description provided for @editReport.
  ///
  /// In en, this message translates to:
  /// **'Edit report'**
  String get editReport;

  /// No description provided for @reportDetails.
  ///
  /// In en, this message translates to:
  /// **'Report details'**
  String get reportDetails;

  /// No description provided for @fieldTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get fieldTitle;

  /// No description provided for @fieldReportType.
  ///
  /// In en, this message translates to:
  /// **'Report type'**
  String get fieldReportType;

  /// No description provided for @fieldCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get fieldCategory;

  /// No description provided for @fieldDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get fieldDescription;

  /// No description provided for @fieldLocation.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get fieldLocation;

  /// No description provided for @fieldDate.
  ///
  /// In en, this message translates to:
  /// **'Relevant date'**
  String get fieldDate;

  /// No description provided for @fieldImage.
  ///
  /// In en, this message translates to:
  /// **'Photo (optional)'**
  String get fieldImage;

  /// No description provided for @titleHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Brown wallet'**
  String get titleHint;

  /// No description provided for @descriptionHint.
  ///
  /// In en, this message translates to:
  /// **'Details that help identify the item'**
  String get descriptionHint;

  /// No description provided for @locationHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Central library, second floor'**
  String get locationHint;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @markRecovered.
  ///
  /// In en, this message translates to:
  /// **'Mark as recovered'**
  String get markRecovered;

  /// No description provided for @pickImage.
  ///
  /// In en, this message translates to:
  /// **'Pick photo'**
  String get pickImage;

  /// No description provided for @removeImage.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get removeImage;

  /// No description provided for @pickDate.
  ///
  /// In en, this message translates to:
  /// **'Pick date'**
  String get pickDate;

  /// No description provided for @confirmDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete report?'**
  String get confirmDeleteTitle;

  /// No description provided for @confirmDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'This permanently removes the report from this device and cannot be undone.'**
  String get confirmDeleteMessage;

  /// No description provided for @emptyReportsTitle.
  ///
  /// In en, this message translates to:
  /// **'No reports yet'**
  String get emptyReportsTitle;

  /// No description provided for @emptyReportsMessage.
  ///
  /// In en, this message translates to:
  /// **'Create your first report to log a lost or found item.'**
  String get emptyReportsMessage;

  /// No description provided for @emptySearchTitle.
  ///
  /// In en, this message translates to:
  /// **'No matching reports'**
  String get emptySearchTitle;

  /// No description provided for @emptySearchMessage.
  ///
  /// In en, this message translates to:
  /// **'Try a different search term or clear the filters.'**
  String get emptySearchMessage;

  /// No description provided for @clearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get clearFilters;

  /// No description provided for @validationTitleRequired.
  ///
  /// In en, this message translates to:
  /// **'Title is required.'**
  String get validationTitleRequired;

  /// No description provided for @validationTitleMax.
  ///
  /// In en, this message translates to:
  /// **'Title must be at most 80 characters.'**
  String get validationTitleMax;

  /// No description provided for @validationDescriptionMin.
  ///
  /// In en, this message translates to:
  /// **'Description must be at least 10 characters.'**
  String get validationDescriptionMin;

  /// No description provided for @validationDescriptionMax.
  ///
  /// In en, this message translates to:
  /// **'Description must be at most 500 characters.'**
  String get validationDescriptionMax;

  /// No description provided for @validationLocationRequired.
  ///
  /// In en, this message translates to:
  /// **'Location is required.'**
  String get validationLocationRequired;

  /// No description provided for @validationLocationMax.
  ///
  /// In en, this message translates to:
  /// **'Location must be at most 120 characters.'**
  String get validationLocationMax;

  /// No description provided for @validationDateFuture.
  ///
  /// In en, this message translates to:
  /// **'The relevant date cannot be in the future.'**
  String get validationDateFuture;

  /// No description provided for @imageUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Photo picking is not available on this platform.'**
  String get imageUnavailable;

  /// No description provided for @reportCreated.
  ///
  /// In en, this message translates to:
  /// **'Report saved.'**
  String get reportCreated;

  /// No description provided for @reportUpdated.
  ///
  /// In en, this message translates to:
  /// **'Report updated.'**
  String get reportUpdated;

  /// No description provided for @reportDeleted.
  ///
  /// In en, this message translates to:
  /// **'Report deleted.'**
  String get reportDeleted;

  /// No description provided for @statusRecoveredMessage.
  ///
  /// In en, this message translates to:
  /// **'Marked as recovered.'**
  String get statusRecoveredMessage;

  /// No description provided for @myReportsTitle.
  ///
  /// In en, this message translates to:
  /// **'Reports on this device'**
  String get myReportsTitle;

  /// No description provided for @myReportsNote.
  ///
  /// In en, this message translates to:
  /// **'This version has no sign-in. Reports are stored on this device only and are not synced between users or devices.'**
  String get myReportsNote;

  /// No description provided for @createdAtLabel.
  ///
  /// In en, this message translates to:
  /// **'Created'**
  String get createdAtLabel;

  /// No description provided for @updatedAtLabel.
  ///
  /// In en, this message translates to:
  /// **'Last updated'**
  String get updatedAtLabel;

  /// No description provided for @relevantDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Relevant date'**
  String get relevantDateLabel;

  /// No description provided for @languageSwitchTooltip.
  ///
  /// In en, this message translates to:
  /// **'Switch language'**
  String get languageSwitchTooltip;

  /// No description provided for @themeSwitchTooltip.
  ///
  /// In en, this message translates to:
  /// **'Switch light / dark theme'**
  String get themeSwitchTooltip;

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errorGeneric;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'fa'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'fa':
      return AppLocalizationsFa();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
