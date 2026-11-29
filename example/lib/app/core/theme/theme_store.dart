import 'package:mobx/mobx.dart';

import '../domain/app_theme_mode.dart';

part 'theme_store.g.dart';

/// Observable theme mode of the app. `AppWidget` watches it, so a change
/// redraws the whole app at once.
class ThemeStore = ThemeStoreBase with _$ThemeStore;

/// Base of [ThemeStore], used by mobx_codegen.
abstract class ThemeStoreBase with Store {
  /// Mode in use.
  @observable
  AppThemeMode mode = AppThemeMode.fallback;

  @action
  void setMode(AppThemeMode value) => mode = value;
}
