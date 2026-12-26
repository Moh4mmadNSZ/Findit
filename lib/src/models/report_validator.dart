import '../generated/app_localizations.dart';

/// Pure validation rules for report input.
///
/// Validation lives here (not inside widgets) so it can be unit-tested
/// without pumping a widget tree, and so the same rules apply everywhere.
/// Each method returns `null` when the value is valid, or a localized error
/// message when it is not — the standard Flutter `TextFormField.validator`
/// contract.
class ReportValidator {
  static const int maxTitleLength = 80;
  static const int minDescriptionLength = 10;
  static const int maxDescriptionLength = 500;
  static const int maxLocationLength = 120;

  static String? validateTitle(String? value, AppLocalizations l10n) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) {
      return l10n.validationTitleRequired;
    }
    if (text.length > maxTitleLength) {
      return l10n.validationTitleMax;
    }
    return null;
  }

  static String? validateDescription(String? value, AppLocalizations l10n) {
    final text = value?.trim() ?? '';
    if (text.length < minDescriptionLength) {
      return l10n.validationDescriptionMin;
    }
    if (text.length > maxDescriptionLength) {
      return l10n.validationDescriptionMax;
    }
    return null;
  }

  static String? validateLocation(String? value, AppLocalizations l10n) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) {
      return l10n.validationLocationRequired;
    }
    if (text.length > maxLocationLength) {
      return l10n.validationLocationMax;
    }
    return null;
  }

  /// The relevant date may be today or in the past, but never in the future.
  /// [now] is injectable so tests do not depend on the wall clock.
  static String? validateRelevantDate(
    DateTime? value,
    AppLocalizations l10n, {
    DateTime? now,
  }) {
    if (value == null) return null; // The form guarantees a date is chosen.
    final reference = now ?? DateTime.now();
    // Compare calendar days, so any time on "today" is still valid.
    final today = DateTime(reference.year, reference.month, reference.day);
    final valueDay = DateTime(value.year, value.month, value.day);
    if (valueDay.isAfter(today)) return l10n.validationDateFuture;
    return null;
  }
}
