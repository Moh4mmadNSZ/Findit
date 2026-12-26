import 'package:sqflite/sqflite.dart';

import '../models/lost_item.dart';

/// Data-access layer for reports.
///
/// Every SQL statement is parameterized (`?` placeholders) so user input is
/// never concatenated into query text. The UI talks only to this class —
/// screens never write SQL themselves.
class ReportRepository {
  ReportRepository(this._db);

  final Database _db;

  static const String _table = 'reports';

  /// Inserts a new report and returns its generated primary key.
  Future<int> insert(LostItem item) {
    return _db.insert(_table, item.toMap(includeId: false));
  }

  /// Updates the report with the given [id] in place.
  ///
  /// Editing never inserts a second row: the `where` clause pins the update
  /// to exactly one record. Returns the number of affected rows.
  Future<int> update(LostItem item) async {
    final id = item.id;
    if (id == null) {
      throw ArgumentError('Cannot update a LostItem without an id.');
    }
    return _db.update(
      _table,
      item.toMap(includeId: true),
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Deletes the report with the given [id]. Returns rows removed (0 or 1).
  Future<int> delete(int id) {
    return _db.delete(_table, where: 'id = ?', whereArgs: [id]);
  }

  /// Loads one report by id, or `null` when it does not exist.
  Future<LostItem?> findById(int id) async {
    final rows = await _db.query(
      _table,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return LostItem.fromMap(rows.first);
  }

  /// Loads reports matching the combined search term and filters.
  ///
  /// All conditions are AND-ed together, newest first. Empty parameters are
  /// ignored, so callers can pass whichever subset they need.
  Future<List<LostItem>> query({
    String search = '',
    ReportType? type,
    ItemCategory? category,
    ItemStatus? status,
  }) async {
    final conditions = <String>[];
    final args = <Object?>[];

    final term = search.trim();
    if (term.isNotEmpty) {
      conditions.add('(title LIKE ? OR description LIKE ?)');
      final like = '%$term%';
      args
        ..add(like)
        ..add(like);
    }
    if (type != null) {
      conditions.add('type = ?');
      args.add(type.name);
    }
    if (category != null) {
      conditions.add('category = ?');
      args.add(category.name);
    }
    if (status != null) {
      conditions.add('status = ?');
      args.add(status.name);
    }

    final rows = await _db.query(
      _table,
      where: conditions.isEmpty ? null : conditions.join(' AND '),
      whereArgs: args,
      orderBy: 'created_at DESC',
    );
    return rows.map(LostItem.fromMap).toList();
  }

  /// Marks a report as recovered. Returns `true` when a row was changed.
  ///
  /// Note: this only records the reporter's claim — the app cannot verify
  /// that the item was actually returned to its owner.
  Future<bool> markRecovered(int id) async {
    final count = await _db.update(
      _table,
      {
        'status': ItemStatus.recovered.name,
        'updated_at': DateTime.now().millisecondsSinceEpoch,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
    return count > 0;
  }
}
