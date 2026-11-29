import 'package:shared_preferences/shared_preferences.dart';

import '../domain/app_theme_mode.dart';

/// Saves the [AppThemeMode] in shared_preferences, so the app opens with the
/// look the operator picked.
class AppThemeStorage {
  /// Key of the theme mode in shared_preferences.
  static const storageKey = 'app.theme.v1';

  /// The saved mode, or [AppThemeMode.fallback].
  Future<AppThemeMode> read() async {
    final prefs = await SharedPreferences.getInstance();
    return AppThemeMode.values.asNameMap()[prefs.getString(storageKey)] ??
        AppThemeMode.fallback;
  }

  /// Saves [mode].
  Future<void> write(AppThemeMode mode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(storageKey, mode.name);
  }
}
