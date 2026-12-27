import 'package:findit/src/app.dart';
import 'package:findit/src/data/report_repository.dart';
import 'package:findit/src/models/lost_item.dart';
import 'package:findit/src/services/settings_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/app_wrapper.dart';
import '../helpers/test_database.dart';

/// Regression tests for the language-switch button.
///
/// These pump the real root widget [FindItApp] (not a wrapper) and verify
/// observable behavior: the rendered UI strings, the text direction, and
/// persistence across a simulated restart. Strings come from the generated
/// AppLocalizations (ARB-backed), so asserting on translated text proves the
/// whole localization pipeline, not implementation details.
void main() {
  late TestDatabase testDb;
  late ReportRepository repo;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    testDb = await openTestDatabase();
    repo = ReportRepository(testDb.db);
  });

  tearDown(() async {
    await testDb.close();
  });

  Future<SettingsService> loadSettings() async {
    final settings = SettingsService();
    await settings.load();
    return settings;
  }

  Future<void> pumpApp(WidgetTester tester, SettingsService settings) async {
    useTallCanvas(tester);
    await tester.pumpWidget(FindItApp(repository: repo, settings: settings));
    await tester.pumpAndSettle();
  }

  Future<void> tapSwitchLanguage(WidgetTester tester) async {
    await tester.tap(find.byIcon(Icons.translate_outlined));
    await tester.pumpAndSettle();
  }

  testWidgets('starts in English and tapping the switch shows Persian', (
    tester,
  ) async {
    final settings = await loadSettings();
    await pumpApp(tester, settings);

    // English UI first (device/test locale is English, no saved preference).
    expect(find.text('Browse'), findsOneWidget);
    expect(find.text('University lost & found'), findsOneWidget);
    expect(find.text('جست‌وجو'), findsNothing);

    await tapSwitchLanguage(tester);

    // Persian UI: navigation label and tagline come from app_fa.arb.
    expect(find.text('جست‌وجو'), findsOneWidget);
    expect(find.text('گم‌شده‌های دانشگاه'), findsOneWidget);
    expect(find.text('Browse'), findsNothing);
  });

  testWidgets('the switch works in both directions, repeatedly', (
    tester,
  ) async {
    final settings = await loadSettings();
    await pumpApp(tester, settings);

    // English -> Persian.
    await tapSwitchLanguage(tester);
    expect(find.text('جست‌وجو'), findsOneWidget);
    expect(find.text('Browse'), findsNothing);

    // Persian -> English (this is the direction that was broken).
    await tapSwitchLanguage(tester);
    expect(find.text('Browse'), findsOneWidget);
    expect(find.text('University lost & found'), findsOneWidget);
    expect(find.text('جست‌وجو'), findsNothing);

    // And back again, to prove it is a stable toggle.
    await tapSwitchLanguage(tester);
    expect(find.text('جست‌وجو'), findsOneWidget);
    expect(find.text('Browse'), findsNothing);
  });

  testWidgets('text direction follows the selected locale (LTR/RTL)', (
    tester,
  ) async {
    final settings = await loadSettings();
    await pumpApp(tester, settings);

    final scaffoldContext = tester.element(find.byType(Scaffold).first);
    expect(Directionality.of(scaffoldContext), TextDirection.ltr);

    await tapSwitchLanguage(tester);

    expect(
      Directionality.of(tester.element(find.byType(Scaffold).first)),
      TextDirection.rtl,
    );

    // Switching back restores LTR.
    await tapSwitchLanguage(tester);
    expect(
      Directionality.of(tester.element(find.byType(Scaffold).first)),
      TextDirection.ltr,
    );
  });

  testWidgets('the selected language is restored after a restart', (
    tester,
  ) async {
    final settings = await loadSettings();
    await pumpApp(tester, settings);

    await tapSwitchLanguage(tester);
    expect(find.text('جست‌وجو'), findsOneWidget);

    // Simulate an app restart: a fresh SettingsService reads the persisted
    // value, exactly like main() does before runApp.
    final restarted = await loadSettings();
    expect(restarted.locale?.languageCode, 'fa');

    await pumpApp(tester, restarted);
    expect(find.text('جست‌وجو'), findsOneWidget);
    expect(find.text('Browse'), findsNothing);
  });

  testWidgets('switching language keeps stored reports intact', (tester) async {
    await repo.insert(
      LostItem(
        title: 'Brown wallet',
        type: ReportType.lost,
        category: ItemCategory.wallet,
        description: 'Leather wallet with a student card inside',
        location: 'Central library',
        relevantDate: DateTime(2026, 12, 1),
        createdAt: DateTime(2026, 12, 20, 8),
        updatedAt: DateTime(2026, 12, 20, 8),
      ),
    );

    final settings = await loadSettings();
    await pumpApp(tester, settings);
    expect(find.text('Brown wallet'), findsOneWidget);

    await tapSwitchLanguage(tester);

    // User data survives the locale change: the report still renders and is
    // still in SQLite.
    expect(find.text('Brown wallet'), findsOneWidget);
    expect(await repo.query(), hasLength(1));
  });
}
