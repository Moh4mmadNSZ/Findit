/// Domain model for a single lost/found report.
///
/// A [LostItem] is the object the whole application works with: the UI builds
/// them, [ReportRepository] persists them, and SQLite stores them as rows.
/// Keeping this class small and explicit makes the data flow easy to trace.
library;

/// Whether the report describes an item that was lost or found.
enum ReportType {
  lost,
  found;

  /// Parses the stored name back into an enum value.
  static ReportType fromName(String name) {
    return ReportType.values.firstWhere(
      (value) => value.name == name,
      orElse: () => throw ArgumentError('Unknown report type: $name'),
    );
  }
}

/// Lifecycle of a report. [active] means "still looking",
/// [recovered] means the reporter marked it as resolved.
enum ItemStatus {
  active,
  recovered;

  static ItemStatus fromName(String name) {
    return ItemStatus.values.firstWhere(
      (value) => value.name == name,
      orElse: () => throw ArgumentError('Unknown status: $name'),
    );
  }
}

/// Categories a report can be filed under.
enum ItemCategory {
  wallet,
  documents,
  electronics,
  keys,
  clothing,
  other;

  static ItemCategory fromName(String name) {
    return ItemCategory.values.firstWhere(
      (value) => value.name == name,
      orElse: () => throw ArgumentError('Unknown category: $name'),
    );
  }
}

/// Immutable report entity.
///
/// [id] is `null` until the row is inserted into SQLite (auto-increment
/// primary key). All dates are stored in the database as milliseconds since
/// the Unix epoch and converted back here.
class LostItem {
  const LostItem({
    this.id,
    required this.title,
    required this.type,
    required this.category,
    required this.description,
    required this.location,
    required this.relevantDate,
    this.imagePath,
    this.status = ItemStatus.active,
    required this.createdAt,
    required this.updatedAt,
  });

  final int? id;
  final String title;
  final ReportType type;
  final ItemCategory category;
  final String description;
  final String location;

  /// The date the item was lost or found (chosen by the user).
  final DateTime relevantDate;

  /// Local file path of an optional photo, or `null` when no photo exists.
  final String? imagePath;
  final ItemStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// Rebuilds a [LostItem] from a SQLite row.
  factory LostItem.fromMap(Map<String, Object?> map) {
    return LostItem(
      id: map['id'] as int?,
      title: map['title'] as String,
      type: ReportType.fromName(map['type'] as String),
      category: ItemCategory.fromName(map['category'] as String),
      description: map['description'] as String,
      location: map['location'] as String,
      relevantDate: DateTime.fromMillisecondsSinceEpoch(
        map['relevant_date'] as int,
      ),
      imagePath: map['image_path'] as String?,
      status: ItemStatus.fromName(map['status'] as String? ?? 'active'),
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at'] as int),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(map['updated_at'] as int),
    );
  }

  /// Serializes to a map matching the SQLite columns.
  ///
  /// When [includeId] is `false` the map is used for INSERT statements, so
  /// SQLite assigns a fresh primary key instead of receiving `null`.
  Map<String, Object?> toMap({bool includeId = true}) {
    return {
      if (includeId && id != null) 'id': id,
      'title': title,
      'type': type.name,
      'category': category.name,
      'description': description,
      'location': location,
      'relevant_date': relevantDate.millisecondsSinceEpoch,
      'image_path': imagePath,
      'status': status.name,
      'created_at': createdAt.millisecondsSinceEpoch,
      'updated_at': updatedAt.millisecondsSinceEpoch,
    };
  }

  /// Returns a copy with the given fields replaced. Used when editing a
  /// report or changing its status without mutating the original object.
  LostItem copyWith({
    int? id,
    String? title,
    ReportType? type,
    ItemCategory? category,
    String? description,
    String? location,
    DateTime? relevantDate,
    String? imagePath,
    ItemStatus? status,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return LostItem(
      id: id ?? this.id,
      title: title ?? this.title,
      type: type ?? this.type,
      category: category ?? this.category,
      description: description ?? this.description,
      location: location ?? this.location,
      relevantDate: relevantDate ?? this.relevantDate,
      imagePath: imagePath ?? this.imagePath,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// True when [query] appears in the title or description
  /// (case-insensitive substring match). An empty query matches everything.
  ///
  /// This mirrors the SQL `LIKE` search in [ReportRepository.query] and is
  /// used by unit tests and in-memory filtering.
  bool matchesSearch(String query) {
    final term = query.trim().toLowerCase();
    if (term.isEmpty) return true;
    return title.toLowerCase().contains(term) ||
        description.toLowerCase().contains(term);
  }

  /// True when the item passes every non-null filter. Used to combine the
  /// search term with type/category/status filters consistently.
  bool matchesFilters({
    ReportType? type,
    ItemCategory? category,
    ItemStatus? status,
  }) {
    if (type != null && this.type != type) return false;
    if (category != null && this.category != category) return false;
    if (status != null && this.status != status) return false;
    return true;
  }

  @override
  String toString() => 'LostItem(#$id, ${type.name}, "$title", ${status.name})';
}
