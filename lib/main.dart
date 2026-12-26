import 'package:material_ui/material_ui.dart';

import 'src/app.dart';
import 'src/data/database_helper.dart';
import 'src/data/report_repository.dart';
import 'src/services/settings_service.dart';

/// Entry point.
///
/// Startup order matters:
/// 1. Bind the Flutter engine.
/// 2. Load saved preferences (language, theme) before the first frame.
/// 3. Open (and migrate) the SQLite database before the UI needs it.
/// 4. Run the app with the repository already connected.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final settings = SettingsService();
  await settings.load();

  final database = await DatabaseHelper.instance.database;

  runApp(FindItApp(repository: ReportRepository(database), settings: settings));
}
