import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/terminal_settings.dart';
import 'models/terminal_settings_model.dart';

/// Saves the [TerminalSettings] in shared_preferences, so the app starts the
/// same gateway after a restart.
class TerminalSettingsStorage {
  /// Key of the settings in shared_preferences.
  static const storageKey = 'terminal.settings.v1';

  /// The saved settings, or null when there are none or they cannot be read.
  Future<TerminalSettings?> read() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(storageKey);
    if (raw == null) return null;
    try {
      final json = jsonDecode(raw);
      if (json is! Map<String, Object?>) return null;
      return TerminalSettingsModel.fromJson(json).toEntity();
    } on FormatException {
      return null;
    } on TypeError {
      return null;
    }
  }

  /// Saves [settings].
  Future<void> write(TerminalSettings settings) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      storageKey,
      jsonEncode(TerminalSettingsModel.fromEntity(settings).toJson()),
    );
  }
}
