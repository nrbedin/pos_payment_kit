import 'package:flutter/material.dart';

import '../domain/app_theme_mode.dart';
import '../l10n/l10n.dart';

/// How each [AppThemeMode] shows in Flutter and in the theme menu.
extension AppThemeModeUi on AppThemeMode {
  /// The Flutter [ThemeMode].
  ThemeMode get themeMode => switch (this) {
        AppThemeMode.system => ThemeMode.system,
        AppThemeMode.light => ThemeMode.light,
        AppThemeMode.dark => ThemeMode.dark,
      };

  /// Icon of the mode.
  IconData get icon => switch (this) {
        AppThemeMode.system => Icons.brightness_auto,
        AppThemeMode.light => Icons.light_mode,
        AppThemeMode.dark => Icons.dark_mode,
      };

  /// Name of the mode, in the app language.
  String label(BuildContext context) => switch (this) {
        AppThemeMode.system => context.l10n.themeSystem,
        AppThemeMode.light => context.l10n.themeLight,
        AppThemeMode.dark => context.l10n.themeDark,
      };
}
