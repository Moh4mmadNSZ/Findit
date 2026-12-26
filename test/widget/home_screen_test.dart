import 'package:findit/src/data/report_repository.dart';
import 'package:findit/src/models/lost_item.dart';
import 'package:findit/src/ui/screens/home_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/app_wrapper.dart';
import '../helpers/test_database.dart';

void main() {
  late TestDatabase testDb;
  late ReportRepository repo;

  setUp(() async {
    testDb = await openTestDatabase();
    repo = ReportRepository(testDb.db);

    // Three deterministic reports:
    // 1. lost wallet (active)
    // 2. found umbrella, description mentions "cafeteria"
    // 3. lost ID card near the library, recovered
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
    await repo.insert(
      LostItem(
        title: 'Blue umbrella',
        type: ReportType.found,
        category: ItemCategory.other,
        description: 'Found near the cafeteria entrance',
        location: 'Cafeteria',
        relevantDate: DateTime(2026, 12, 2),
        createdAt: DateTime(2026, 12, 21, 8),
        updatedAt: DateTime(2026, 12, 21, 8),
      ),
    );
    await repo.insert(
      LostItem(
        title: 'Student ID card',
        type: ReportType.lost,
        category: ItemCategory.documents,
        description: 'Lost near the library entrance',
        location: 'Library gate',
        relevantDate: DateTime(2026, 12, 3),
        status: ItemStatus.recovered,
        createdAt: DateTime(2026, 12, 22, 8),
        updatedAt: DateTime(2026, 12, 23, 8),
      ),
    );
  });

  tearDown(() async {
    await testDb.close();
  });

  Future<void> pumpHome(WidgetTester tester) async {
    useTallCanvas(tester);
    await tester.pumpWidget(
      wrapWithApp(
        HomeScreen(
          repository: repo,
          isDark: false,
          onToggleLocale: () {},
          onToggleTheme: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('home lists every stored report', (tester) async {
    await pumpHome(tester);

    expect(find.text('Brown wallet'), findsOneWidget);
    expect(find.text('Blue umbrella'), findsOneWidget);
    expect(find.text('Student ID card'), findsOneWidget);
  });

  testWidgets('search narrows the list', (tester) async {
    await pumpHome(tester);

    await tester.enterText(find.byType(TextField), 'umbrella');
    await tester.pumpAndSettle();

    expect(find.text('Blue umbrella'), findsOneWidget);
    expect(find.text('Brown wallet'), findsNothing);
  });

  testWidgets('type filter combines with the search term', (tester) async {
    await pumpHome(tester);

    // "near" appears in the umbrella and ID card reports.
    await tester.enterText(find.byType(TextField), 'near');
    await tester.pumpAndSettle();
    expect(find.text('Blue umbrella'), findsOneWidget);
    expect(find.text('Student ID card'), findsOneWidget);

    // Adding the Found filter keeps only the umbrella.
    await tester.tap(find.widgetWithText(ChoiceChip, 'Found'));
    await tester.pumpAndSettle();

    expect(find.text('Blue umbrella'), findsOneWidget);
    expect(find.text('Student ID card'), findsNothing);
    expect(find.text('Brown wallet'), findsNothing);
  });

  testWidgets('category filter works on its own', (tester) async {
    await pumpHome(tester);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Wallet & money'));
    await tester.pumpAndSettle();

    expect(find.text('Brown wallet'), findsOneWidget);
    expect(find.text('Blue umbrella'), findsNothing);
    expect(find.text('Student ID card'), findsNothing);
  });

  testWidgets(
    'no results shows the empty-search state and clearing restores the list',
    (tester) async {
      await pumpHome(tester);

      await tester.enterText(find.byType(TextField), 'zzz-nothing');
      await tester.pumpAndSettle();

      expect(find.text('No matching reports'), findsOneWidget);

      await tester.tap(find.text('Clear filters'));
      await tester.pumpAndSettle();

      expect(find.text('Brown wallet'), findsOneWidget);
      expect(find.text('Blue umbrella'), findsOneWidget);
      expect(find.text('Student ID card'), findsOneWidget);
    },
  );

  testWidgets('the empty database shows the first-report state', (
    tester,
  ) async {
    // Fresh repo with no rows. Real file I/O must run outside the
    // fake-async zone, hence runAsync.
    late TestDatabase emptyDb;
    await tester.runAsync(() async {
      emptyDb = await openTestDatabase();
    });
    addTearDown(emptyDb.close);
    final emptyRepo = ReportRepository(emptyDb.db);

    useTallCanvas(tester);
    await tester.pumpWidget(
      wrapWithApp(
        HomeScreen(
          repository: emptyRepo,
          isDark: false,
          onToggleLocale: () {},
          onToggleTheme: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('No reports yet'), findsOneWidget);
    expect(
      find.text('Create your first report to log a lost or found item.'),
      findsOneWidget,
    );
  });
}
