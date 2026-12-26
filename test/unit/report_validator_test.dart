import 'package:findit/src/generated/app_localizations.dart';
import 'package:findit/src/models/report_validator.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Locale;

void main() {
  // Load the real English bundle so assertions check actual messages.
  late AppLocalizations l10n;

  setUpAll(() async {
    l10n = await AppLocalizations.delegate.load(const Locale('en'));
  });

  group('validateTitle', () {
    test('rejects empty and whitespace-only input', () {
      expect(ReportValidator.validateTitle('', l10n), isNotNull);
      expect(ReportValidator.validateTitle('   ', l10n), isNotNull);
      expect(ReportValidator.validateTitle(null, l10n), isNotNull);
    });

    test('accepts a normal title', () {
      expect(ReportValidator.validateTitle('Brown wallet', l10n), isNull);
    });

    test('enforces the maximum length', () {
      final ok = 'a' * ReportValidator.maxTitleLength;
      final tooLong = 'a' * (ReportValidator.maxTitleLength + 1);
      expect(ReportValidator.validateTitle(ok, l10n), isNull);
      expect(ReportValidator.validateTitle(tooLong, l10n), isNotNull);
    });
  });

  group('validateDescription', () {
    test('rejects input shorter than the minimum', () {
      final short = 'a' * (ReportValidator.minDescriptionLength - 1);
      expect(ReportValidator.validateDescription(short, l10n), isNotNull);
    });

    test('accepts the minimum length', () {
      final ok = 'a' * ReportValidator.minDescriptionLength;
      expect(ReportValidator.validateDescription(ok, l10n), isNull);
    });

    test('rejects input longer than the maximum', () {
      final tooLong = 'a' * (ReportValidator.maxDescriptionLength + 1);
      expect(ReportValidator.validateDescription(tooLong, l10n), isNotNull);
    });
  });

  group('validateLocation', () {
    test('rejects empty input', () {
      expect(ReportValidator.validateLocation('', l10n), isNotNull);
    });

    test('enforces the maximum length', () {
      final ok = 'b' * ReportValidator.maxLocationLength;
      final tooLong = 'b' * (ReportValidator.maxLocationLength + 1);
      expect(ReportValidator.validateLocation(ok, l10n), isNull);
      expect(ReportValidator.validateLocation(tooLong, l10n), isNotNull);
    });
  });

  group('validateRelevantDate', () {
    final now = DateTime(2026, 12, 26, 12);

    test('a null date is left to the form (not an error here)', () {
      expect(
        ReportValidator.validateRelevantDate(null, l10n, now: now),
        isNull,
      );
    });

    test('rejects a future day', () {
      final future = DateTime(2026, 12, 27);
      expect(
        ReportValidator.validateRelevantDate(future, l10n, now: now),
        isNotNull,
      );
    });

    test('accepts today even with a time component', () {
      final todayLate = DateTime(2026, 12, 26, 23, 59);
      expect(
        ReportValidator.validateRelevantDate(todayLate, l10n, now: now),
        isNull,
      );
    });

    test('accepts past dates', () {
      final past = DateTime(2025, 1, 15);
      expect(
        ReportValidator.validateRelevantDate(past, l10n, now: now),
        isNull,
      );
    });
  });
}
