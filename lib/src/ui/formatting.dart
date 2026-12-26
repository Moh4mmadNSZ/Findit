import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

/// Locale-aware date formatting shared by all screens.
///
/// With the `fa` locale, `intl` renders the Persian (Solar Hijri) calendar,
/// which is what Persian-speaking users expect.
String formatDate(BuildContext context, DateTime date) {
  final locale = Localizations.localeOf(context).toLanguageTag();
  return DateFormat.yMMMd(locale).format(date);
}

String formatDateTime(BuildContext context, DateTime date) {
  final locale = Localizations.localeOf(context).toLanguageTag();
  return DateFormat.yMMMd(locale).add_Hm().format(date);
}
