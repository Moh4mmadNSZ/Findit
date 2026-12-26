import 'package:material_ui/material_ui.dart';

import 'data/report_repository.dart';
import 'generated/app_localizations.dart';
import 'services/settings_service.dart';
import 'ui/screens/home_screen.dart';
import 'ui/theme.dart';

/// Root widget: wires localization, theming and the home screen together.
///
/// The repository and settings service are injected through the constructor
/// so widget tests can substitute isolated databases and mock preferences.
class FindItApp extends StatefulWidget {
  const FindItApp({
    super.key,
    required this.repository,
    required this.settings,
  });

  final ReportRepository repository;
  final SettingsService settings;

  @override
  State<FindItApp> createState() => _FindItAppState();
}

class _FindItAppState extends State<FindItApp> {
  Locale? _locale;
  ThemeMode _themeMode = ThemeMode.system;

  @override
  void initState() {
    super.initState();
    _locale = widget.settings.locale;
    _themeMode = widget.settings.themeMode;
  }

  void _toggleLocale() {
    final current = _locale ?? Localizations.localeOf(context).languageCode;
    final next = current == 'fa' ? const Locale('en') : const Locale('fa');
    setState(() => _locale = next);
    widget.settings.setLocale(next);
  }

  void _toggleTheme() {
    final isDark = _isDarkCurrently();
    final next = isDark ? ThemeMode.light : ThemeMode.dark;
    setState(() => _themeMode = next);
    widget.settings.setThemeMode(next);
  }

  bool _isDarkCurrently() {
    if (_themeMode == ThemeMode.dark) return true;
    if (_themeMode == ThemeMode.light) return false;
    return MediaQuery.platformBrightnessOf(context) == Brightness.dark;
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      onGenerateTitle: (context) => AppLocalizations.of(context)!.appTitle,
      locale: _locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      // Hide the red diagonal "DEBUG" banner: this is a finished student app,
      // not a development scaffold. Debugging itself stays fully enabled.
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: _themeMode,
      home: HomeScreen(
        repository: widget.repository,
        isDark: _isDarkCurrently(),
        onToggleLocale: _toggleLocale,
        onToggleTheme: _toggleTheme,
      ),
    );
  }
}
