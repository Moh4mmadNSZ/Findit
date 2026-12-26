import 'package:findit/src/data/report_repository.dart';
import 'package:findit/src/models/lost_item.dart';
import 'package:findit/src/ui/screens/report_form_screen.dart';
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
  });

  tearDown(() async {
    await testDb.close();
  });

  testWidgets(
    'submitting an empty form shows validation errors and saves nothing',
    (tester) async {
      useTallCanvas(tester);
      await tester.pumpWidget(wrapWithApp(ReportFormScreen(repository: repo)));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(find.text('Title is required.'), findsOneWidget);
      expect(
        find.text('Description must be at least 10 characters.'),
        findsOneWidget,
      );
      expect(find.text('Location is required.'), findsOneWidget);

      // Nothing reached the database.
      expect(await repo.query(), isEmpty);
    },
  );

  testWidgets('a short description is rejected', (tester) async {
    useTallCanvas(tester);
    await tester.pumpWidget(wrapWithApp(ReportFormScreen(repository: repo)));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).first, 'Wallet');
    await tester.enterText(find.byType(TextFormField).at(1), 'tiny');
    await tester.enterText(find.byType(TextFormField).at(2), 'Library');

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(
      find.text('Description must be at least 10 characters.'),
      findsOneWidget,
    );
    expect(await repo.query(), isEmpty);
  });

  testWidgets('valid input creates a report in the database', (tester) async {
    useTallCanvas(tester);
    await tester.pumpWidget(wrapWithApp(ReportFormScreen(repository: repo)));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).first, 'Brown wallet');
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'Leather wallet with a student card inside',
    );
    await tester.enterText(
      find.byType(TextFormField).at(2),
      'Central library, second floor',
    );

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    final items = await repo.query();
    expect(items, hasLength(1));
    final item = items.single;
    expect(item.title, 'Brown wallet');
    expect(item.type, ReportType.lost);
    expect(item.category, ItemCategory.other); // default selection
    expect(item.status, ItemStatus.active);
    expect(item.imagePath, isNull);
  });

  testWidgets('editing an existing report updates the row, not a duplicate', (
    tester,
  ) async {
    final id = await repo.insert(
      LostItem(
        title: 'Original title',
        type: ReportType.lost,
        category: ItemCategory.wallet,
        description: 'Original description text',
        location: 'Original location',
        relevantDate: DateTime(2026, 12, 1),
        createdAt: DateTime(2026, 12, 20),
        updatedAt: DateTime(2026, 12, 20),
      ),
    );
    final existing = await repo.findById(id);

    useTallCanvas(tester);
    await tester.pumpWidget(
      wrapWithApp(ReportFormScreen(repository: repo, item: existing)),
    );
    await tester.pumpAndSettle();

    // The form is prefilled with the stored values.
    expect(
      tester
          .widget<TextFormField>(find.byType(TextFormField).first)
          .controller!
          .text,
      'Original title',
    );

    await tester.enterText(find.byType(TextFormField).first, 'Edited title');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    final items = await repo.query();
    expect(items, hasLength(1)); // No duplicate row.
    expect(items.single.id, id);
    expect(items.single.title, 'Edited title');
    // Creation timestamp is preserved; only updated_at moved.
    expect(items.single.createdAt, DateTime(2026, 12, 20));
  });
}
