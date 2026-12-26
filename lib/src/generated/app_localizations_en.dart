// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'FindIt';

  @override
  String get appTagline => 'University lost & found';

  @override
  String get navBrowse => 'Browse';

  @override
  String get navMine => 'My reports';

  @override
  String get searchHint => 'Search title or description…';

  @override
  String get filterAll => 'All';

  @override
  String get filterLost => 'Lost';

  @override
  String get filterFound => 'Found';

  @override
  String get categoryAll => 'All categories';

  @override
  String get categoryWallet => 'Wallet & money';

  @override
  String get categoryDocuments => 'Documents';

  @override
  String get categoryElectronics => 'Electronics';

  @override
  String get categoryKeys => 'Keys';

  @override
  String get categoryClothing => 'Clothing';

  @override
  String get categoryOther => 'Other';

  @override
  String get statusActive => 'Active';

  @override
  String get statusRecovered => 'Recovered';

  @override
  String get typeLost => 'Lost';

  @override
  String get typeFound => 'Found';

  @override
  String get newReport => 'New report';

  @override
  String get editReport => 'Edit report';

  @override
  String get reportDetails => 'Report details';

  @override
  String get fieldTitle => 'Title';

  @override
  String get fieldReportType => 'Report type';

  @override
  String get fieldCategory => 'Category';

  @override
  String get fieldDescription => 'Description';

  @override
  String get fieldLocation => 'Location';

  @override
  String get fieldDate => 'Relevant date';

  @override
  String get fieldImage => 'Photo (optional)';

  @override
  String get titleHint => 'e.g. Brown wallet';

  @override
  String get descriptionHint => 'Details that help identify the item';

  @override
  String get locationHint => 'e.g. Central library, second floor';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get edit => 'Edit';

  @override
  String get markRecovered => 'Mark as recovered';

  @override
  String get pickImage => 'Pick photo';

  @override
  String get removeImage => 'Remove photo';

  @override
  String get pickDate => 'Pick date';

  @override
  String get confirmDeleteTitle => 'Delete report?';

  @override
  String get confirmDeleteMessage =>
      'This permanently removes the report from this device and cannot be undone.';

  @override
  String get emptyReportsTitle => 'No reports yet';

  @override
  String get emptyReportsMessage =>
      'Create your first report to log a lost or found item.';

  @override
  String get emptySearchTitle => 'No matching reports';

  @override
  String get emptySearchMessage =>
      'Try a different search term or clear the filters.';

  @override
  String get clearFilters => 'Clear filters';

  @override
  String get validationTitleRequired => 'Title is required.';

  @override
  String get validationTitleMax => 'Title must be at most 80 characters.';

  @override
  String get validationDescriptionMin =>
      'Description must be at least 10 characters.';

  @override
  String get validationDescriptionMax =>
      'Description must be at most 500 characters.';

  @override
  String get validationLocationRequired => 'Location is required.';

  @override
  String get validationLocationMax =>
      'Location must be at most 120 characters.';

  @override
  String get validationDateFuture =>
      'The relevant date cannot be in the future.';

  @override
  String get imageUnavailable =>
      'Photo picking is not available on this platform.';

  @override
  String get reportCreated => 'Report saved.';

  @override
  String get reportUpdated => 'Report updated.';

  @override
  String get reportDeleted => 'Report deleted.';

  @override
  String get statusRecoveredMessage => 'Marked as recovered.';

  @override
  String get myReportsTitle => 'Reports on this device';

  @override
  String get myReportsNote =>
      'This version has no sign-in. Reports are stored on this device only and are not synced between users or devices.';

  @override
  String get createdAtLabel => 'Created';

  @override
  String get updatedAtLabel => 'Last updated';

  @override
  String get relevantDateLabel => 'Relevant date';

  @override
  String get languageSwitchTooltip => 'Switch language';

  @override
  String get themeSwitchTooltip => 'Switch light / dark theme';

  @override
  String get errorGeneric => 'Something went wrong. Please try again.';

  @override
  String get close => 'Close';
}
