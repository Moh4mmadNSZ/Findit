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
    final current = _activeLanguageCode;
    final next = current == 'fa' ? const Locale('en') : const Locale('fa');
    setState(() => _locale = next);
    widget.settings.setLocale(next);
  }

  /// The language code the UI is currently showing.
  ///
  /// This State sits above [MaterialApp], so there is no Localizations
  /// ancestor here: reading the locale from the context throws. When the user
  /// has no stored preference [_locale] is null and MaterialApp resolved the
  /// device locale itself; mirror that resolution — the first supported
  /// locale matching a device-preferred language, else the first supported
  /// locale (which is what the UI falls back to).
  String get _activeLanguageCode {
    if (_locale != null) return _locale!.languageCode;
    for (final preferred
        in WidgetsBinding.instance.platformDispatcher.locales) {
      for (final supported in AppLocalizations.supportedLocales) {
        if (supported.languageCode == preferred.languageCode) {
          return supported.languageCode;
        }
      }
    }
    return AppLocalizations.supportedLocales.first.languageCode;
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
      // The generated AppLocalizations.localizationsDelegates list carries the
      // flutter_localizations delegates, which target the legacy
      // package:flutter/material.dart types. This app renders with material_ui
      // widgets, so it needs material_ui's own delegate family (its
      // GlobalMaterialLocalizations.delegates covers all 82 languages,
      // including fa, and matches the material_ui/cupertino_ui types the
      // widgets look up). Without this, fa falls back to the en-only default
      // delegate and MaterialLocalizations is missing.
      localizationsDelegates: <LocalizationsDelegate<dynamic>>[
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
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
