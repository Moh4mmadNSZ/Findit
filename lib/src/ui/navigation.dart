import 'package:material_ui/material_ui.dart';

import '../data/report_repository.dart';
import '../models/lost_item.dart';
import 'screens/report_details_screen.dart';
import 'screens/report_form_screen.dart';

/// Central place for report-related navigation so screens do not repeat
/// route-building code.
class ReportNavigation {
  ReportNavigation._();

  /// Opens the details screen for [item]. Returns `true` when the item was
  /// deleted or edited and the list should refresh.
  static Future<bool?> openDetails(
    BuildContext context,
    LostItem item,
    ReportRepository repository,
  ) {
    final id = item.id;
    if (id == null) return Future.value(false);
    return Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => ReportDetailsScreen(itemId: id, repository: repository),
      ),
    );
  }

  /// Opens the create/edit form. [item] == null means "create new".
  /// Returns `true` when the report was saved.
  static Future<bool?> openForm(
    BuildContext context, {
    LostItem? item,
    required ReportRepository repository,
  }) {
    return Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => ReportFormScreen(repository: repository, item: item),
      ),
    );
  }
}
