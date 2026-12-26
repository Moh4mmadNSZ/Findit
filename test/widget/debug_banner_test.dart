import 'package:findit/src/app.dart';
import 'package:findit/src/data/report_repository.dart';
import 'package:findit/src/services/settings_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/app_wrapper.dart';
import '../helpers/test_database.dart';

/// Regression test for the red "DEBUG" banner appearing in the running app.
///
/// In widget tests the framework runs in debug mode with assertions enabled,
/// so [CheckedModeBanner] builds a real [Banner] widget whenever the app's
/// `debugShowCheckedModeBanner` flag is left at its `true` default. The root
/// widget must disable it, which removes the banner from the tree entirely.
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

  testWidgets('the root app does not show the debug banner', (tester) async {
    final settings = await loadSettings();
    useTallCanvas(tester);
    await tester.pumpWidget(FindItApp(repository: repo, settings: settings));
    await tester.pumpAndSettle();

    // No DEBUG banner widget anywhere in the tree.
    expect(find.byType(Banner), findsNothing);

    // The root MaterialApp explicitly disables it (belt and braces).
    final materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(materialApp.debugShowCheckedModeBanner, isFalse);
  });

  testWidgets('debugging features still work with the banner disabled', (
    tester,
  ) async {
    // The fix must not touch debugging itself: the app still renders normally
    // in debug mode (tests run with assertions enabled), the home screen
    // still loads, and the widget tree is otherwise unchanged.
    final settings = await loadSettings();
    useTallCanvas(tester);
    await tester.pumpWidget(FindItApp(repository: repo, settings: settings));
    await tester.pumpAndSettle();

    expect(find.text('No reports yet'), findsOneWidget);
    expect(find.byType(MaterialApp), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
