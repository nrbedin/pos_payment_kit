import 'package:shared_preferences/shared_preferences.dart';

import '../domain/app_language.dart';

/// Saves the [AppLanguage] in shared_preferences, so the app opens in the
/// language the operator picked.
class AppLanguageStorage {
  /// Key of the language in shared_preferences.
  static const storageKey = 'app.language.v1';

  /// The saved language, or [AppLanguage.fallback].
  Future<AppLanguage> read() async {
    final prefs = await SharedPreferences.getInstance();
    return AppLanguage.values.asNameMap()[prefs.getString(storageKey)] ??
        AppLanguage.fallback;
  }

  /// Saves [language].
  Future<void> write(AppLanguage language) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(storageKey, language.name);
  }
}
