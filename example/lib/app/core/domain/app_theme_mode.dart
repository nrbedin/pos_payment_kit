/// Light or dark look of the app, picked in the theme menu.
enum AppThemeMode {
  /// Follows the phone's dark theme setting.
  system,

  /// Always light.
  light,

  /// Always dark.
  dark;

  /// Mode used the first time the app runs.
  static const fallback = AppThemeMode.system;
}
