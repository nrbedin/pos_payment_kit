import '../data/app_theme_storage.dart';
import '../domain/app_theme_mode.dart';
import 'theme_store.dart';

/// Rules of the theme menu: the choice applies at once and is saved.
class ThemeController {
  /// Creates the controller.
  ThemeController(this.store, this._storage);

  /// Observable theme mode.
  final ThemeStore store;
  final AppThemeStorage _storage;

  /// Reads the saved mode.
  Future<void> load() async => store.setMode(await _storage.read());

  /// Switches the app to [mode] and saves it.
  Future<void> change(AppThemeMode mode) async {
    if (mode == store.mode) return;
    store.setMode(mode);
    await _storage.write(mode);
  }
}
