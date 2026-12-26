import 'package:findit/src/models/lost_item.dart';
import 'package:flutter_test/flutter_test.dart';

/// Builds a fully-populated item for assertions.
LostItem buildItem({
  int? id = 1,
  String title = 'Brown wallet',
  ReportType type = ReportType.lost,
  ItemCategory category = ItemCategory.wallet,
  String description = 'Leather wallet with a student card inside',
  String location = 'Central library',
  DateTime? relevantDate,
  String? imagePath,
  ItemStatus status = ItemStatus.active,
  DateTime? createdAt,
  DateTime? updatedAt,
}) {
  final date = relevantDate ?? DateTime(2026, 12, 1);
  final created = createdAt ?? DateTime(2026, 12, 20, 10);
  return LostItem(
    id: id,
    title: title,
    type: type,
    category: category,
    description: description,
    location: location,
    relevantDate: date,
    imagePath: imagePath,
    status: status,
    createdAt: created,
    updatedAt: updatedAt ?? created,
  );
}

void main() {
  group('LostItem serialization', () {
    test('toMap produces a column-shaped map', () {
      final map = buildItem().toMap();
      expect(map['id'], 1);
      expect(map['title'], 'Brown wallet');
      expect(map['type'], 'lost');
      expect(map['category'], 'wallet');
      expect(map['status'], 'active');
      expect(map['image_path'], isNull);
      expect(
        map['relevant_date'],
        DateTime(2026, 12, 1).millisecondsSinceEpoch,
      );
    });

    test('toMap omits the id when includeId is false (INSERT shape)', () {
      final map = buildItem().toMap(includeId: false);
      expect(map.containsKey('id'), isFalse);
    });

    test('fromMap/toMap round-trip preserves every field', () {
      final original = buildItem(
        imagePath: '/tmp/photo.jpg',
        status: ItemStatus.recovered,
        type: ReportType.found,
        category: ItemCategory.electronics,
      );
      final restored = LostItem.fromMap(original.toMap());
      expect(restored.id, original.id);
      expect(restored.title, original.title);
      expect(restored.type, original.type);
      expect(restored.category, original.category);
      expect(restored.description, original.description);
      expect(restored.location, original.location);
      expect(restored.relevantDate, original.relevantDate);
      expect(restored.imagePath, original.imagePath);
      expect(restored.status, original.status);
      expect(restored.createdAt, original.createdAt);
      expect(restored.updatedAt, original.updatedAt);
    });

    test('fromMap defaults a missing status to active (legacy rows)', () {
      final map = buildItem().toMap()..remove('status');
      final item = LostItem.fromMap(map);
      expect(item.status, ItemStatus.active);
    });

    test('fromMap throws on an unknown enum name', () {
      final map = buildItem().toMap()..['type'] = 'stolen';
      expect(() => LostItem.fromMap(map), throwsA(isA<ArgumentError>()));
    });
  });

  group('copyWith', () {
    test('replaces only the given fields', () {
      final original = buildItem();
      final copy = original.copyWith(
        status: ItemStatus.recovered,
        title: 'New title',
      );
      expect(copy.status, ItemStatus.recovered);
      expect(copy.title, 'New title');
      expect(copy.description, original.description);
      expect(copy.id, original.id);
      // The original object is untouched.
      expect(original.status, ItemStatus.active);
    });
  });

  group('matchesSearch', () {
    test('an empty query matches everything', () {
      expect(buildItem().matchesSearch(''), isTrue);
      expect(buildItem().matchesSearch('   '), isTrue);
    });

    test('matches the title case-insensitively', () {
      expect(buildItem().matchesSearch('WALLET'), isTrue);
      expect(buildItem().matchesSearch('brown'), isTrue);
    });

    test('matches the description', () {
      expect(buildItem().matchesSearch('student card'), isTrue);
    });

    test('does not match unrelated text', () {
      expect(buildItem().matchesSearch('umbrella'), isFalse);
    });
  });

  group('matchesFilters', () {
    test('null filters pass everything', () {
      expect(buildItem().matchesFilters(), isTrue);
    });

    test('a mismatching type fails', () {
      expect(buildItem().matchesFilters(type: ReportType.found), isFalse);
      expect(buildItem().matchesFilters(type: ReportType.lost), isTrue);
    });

    test('all filters combine with AND', () {
      final item = buildItem(
        type: ReportType.found,
        category: ItemCategory.keys,
        status: ItemStatus.recovered,
      );
      expect(
        item.matchesFilters(
          type: ReportType.found,
          category: ItemCategory.keys,
          status: ItemStatus.recovered,
        ),
        isTrue,
      );
      expect(
        item.matchesFilters(
          type: ReportType.found,
          category: ItemCategory.wallet,
        ),
        isFalse,
      );
    });
  });

  group('enum parsing', () {
    test('each enum parses its own names', () {
      expect(ReportType.fromName('found'), ReportType.found);
      expect(ItemStatus.fromName('recovered'), ItemStatus.recovered);
      expect(ItemCategory.fromName('keys'), ItemCategory.keys);
    });

    test('unknown names throw ArgumentError', () {
      expect(() => ReportType.fromName('borrowed'), throwsArgumentError);
      expect(() => ItemStatus.fromName('lost-forever'), throwsArgumentError);
      expect(() => ItemCategory.fromName('pets'), throwsArgumentError);
    });
  });
}
