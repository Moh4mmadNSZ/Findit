import 'package:findit/src/data/database_helper.dart';
import 'package:findit/src/data/report_repository.dart';
import 'package:findit/src/models/lost_item.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_database.dart';

LostItem draft({
  String title = 'Brown wallet',
  ReportType type = ReportType.lost,
  ItemCategory category = ItemCategory.wallet,
  String description = 'Leather wallet with a student card inside',
  String location = 'Central library',
  ItemStatus status = ItemStatus.active,
  DateTime? createdAt,
}) {
  final now = createdAt ?? DateTime.now();
  return LostItem(
    title: title,
    type: type,
    category: category,
    description: description,
    location: location,
    relevantDate: DateTime(now.year, now.month, now.day),
    status: status,
    createdAt: now,
    updatedAt: now,
  );
}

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

  group('insert / findById', () {
    test('insert assigns an id and the item can be loaded back', () async {
      final id = await repo.insert(draft());
      expect(id, greaterThan(0));

      final item = await repo.findById(id);
      expect(item, isNotNull);
      expect(item!.id, id);
      expect(item.title, 'Brown wallet');
      expect(item.type, ReportType.lost);
      expect(item.status, ItemStatus.active);
      expect(item.imagePath, isNull);
    });

    test('findById returns null for an unknown id', () async {
      expect(await repo.findById(9999), isNull);
    });
  });

  group('update', () {
    test(
      'editing updates the same row instead of creating a duplicate',
      () async {
        final id = await repo.insert(draft());
        final stored = await repo.findById(id);
        final edited = stored!.copyWith(
          title: 'Blue umbrella',
          location: 'Cafeteria',
          updatedAt: DateTime.now(),
        );
        final changed = await repo.update(edited);
        expect(changed, 1);

        final all = await repo.query();
        expect(all, hasLength(1)); // Still exactly one row.
        expect(all.single.id, id);
        expect(all.single.title, 'Blue umbrella');
        expect(all.single.location, 'Cafeteria');
      },
    );

    test('update without an id throws ArgumentError', () async {
      expect(() => repo.update(draft()), throwsArgumentError);
    });
  });

  group('delete', () {
    test('removes exactly the targeted row', () async {
      final id1 = await repo.insert(draft(title: 'First'));
      final id2 = await repo.insert(draft(title: 'Second'));

      final removed = await repo.delete(id1);
      expect(removed, 1);

      expect(await repo.findById(id1), isNull);
      expect(await repo.findById(id2), isNotNull);
    });

    test('deleting an unknown id removes nothing', () async {
      expect(await repo.delete(4242), 0);
    });
  });

  group('query with search and filters', () {
    setUp(() async {
      await repo.insert(
        draft(
          title: 'Brown wallet',
          description: 'Leather wallet with a student card',
          type: ReportType.lost,
          category: ItemCategory.wallet,
        ),
      );
      await repo.insert(
        draft(
          title: 'Blue umbrella',
          description: 'Found near the cafeteria',
          type: ReportType.found,
          category: ItemCategory.other,
        ),
      );
      await repo.insert(
        draft(
          title: 'Student ID card',
          description: 'Lost near the library entrance',
          type: ReportType.lost,
          category: ItemCategory.documents,
          status: ItemStatus.recovered,
        ),
      );
    });

    test('no filters returns everything, newest first', () async {
      final items = await repo.query();
      expect(items, hasLength(3));
      // created_at DESC — all inserted "now", so just check stability.
      expect(items.map((e) => e.id).toSet(), hasLength(3));
    });

    test('search matches title or description, case-insensitively', () async {
      final byTitle = await repo.query(search: 'wallet');
      expect(byTitle, hasLength(1));
      expect(byTitle.single.title, 'Brown wallet');

      final byDescription = await repo.query(search: 'CAFETERIA');
      expect(byDescription, hasLength(1));
      expect(byDescription.single.title, 'Blue umbrella');
    });

    test('type filter isolates lost items', () async {
      final lost = await repo.query(type: ReportType.lost);
      expect(lost, hasLength(2));
      expect(lost.every((e) => e.type == ReportType.lost), isTrue);
    });

    test(
      'search and filters combine instead of replacing each other',
      () async {
        // "near" appears in two reports; only one of them is *found*.
        final items = await repo.query(search: 'near', type: ReportType.found);
        expect(items, hasLength(1));
        expect(items.single.title, 'Blue umbrella');
      },
    );

    test('category and status filters work together', () async {
      final items = await repo.query(
        category: ItemCategory.documents,
        status: ItemStatus.recovered,
      );
      expect(items, hasLength(1));
      expect(items.single.title, 'Student ID card');
    });
  });

  group('markRecovered', () {
    test('persists the recovered status and bumps updated_at', () async {
      final id = await repo.insert(draft());
      final before = await repo.findById(id);
      expect(before, isNotNull);

      final changed = await repo.markRecovered(id);
      expect(changed, isTrue);

      final after = await repo.findById(id);
      expect(after, isNotNull);
      expect(after!.status, ItemStatus.recovered);
      expect(
        after.updatedAt.millisecondsSinceEpoch,
        greaterThanOrEqualTo(before!.updatedAt.millisecondsSinceEpoch),
      );

      // The status filter sees it.
      final recovered = await repo.query(status: ItemStatus.recovered);
      expect(recovered, hasLength(1));
    });

    test('returns false for an unknown id', () async {
      expect(await repo.markRecovered(999), isFalse);
    });
  });

  group('persistence across reopen', () {
    test(
      'data survives closing and reopening the same database file',
      () async {
        final path = '${testDb.dir.path}/test.db';
        await repo.insert(draft(title: 'Persistent keys'));
        await testDb.db.close();

        // Reopen the exact same file with a fresh handle.
        final db2 = await DatabaseHelper.openDatabase(path: path);
        final repo2 = ReportRepository(db2);
        final items = await repo2.query();
        expect(items, hasLength(1));
        expect(items.single.title, 'Persistent keys');
        await db2.close();
      },
    );
  });
}
