import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persists small user preferences (language, theme mode) across restarts.
///
/// Uses `shared_preferences`, a maintained key-value store. Values are read
/// once at startup in [load] and written whenever the user changes a setting.
class SettingsService {
  static const String _localeKey = 'locale_code';
  static const String _themeModeKey = 'theme_mode';

  SharedPreferences? _prefs;

  /// Must be called (and awaited) before the first read, e.g. in `main`.
  Future<void> load() async {
    _prefs = await SharedPreferences.getInstance();
  }

  /// The saved locale, or `null` to follow the device language.
  Locale? get locale {
    final code = _prefs?.getString(_localeKey);
    if (code == null || code.isEmpty) return null;
    return Locale(code);
  }

  Future<void> setLocale(Locale locale) async {
    await _prefs?.setString(_localeKey, locale.languageCode);
  }

  ThemeMode get themeMode {
    switch (_prefs?.getString(_themeModeKey)) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    await _prefs?.setString(_themeModeKey, mode.name);
  }
}
