import '../data/app_language_storage.dart';
import '../data/terminal_datasource.dart';
import '../domain/app_language.dart';
import 'language_store.dart';

/// Rules of the language menu: the app and the terminal display always use
/// the same language, and the choice is saved.
class LanguageController {
  /// Creates the controller.
  LanguageController(this.store, this._storage, this._terminal);

  /// Observable language.
  final LanguageStore store;
  final AppLanguageStorage _storage;
  final TerminalDatasource _terminal;

  /// Reads the saved language.
  Future<void> load() async => store.setLanguage(await _storage.read());

  /// Switches the app and the terminal to [language].
  ///
  /// The UI changes at once; the terminal restarts in the background with
  /// the new language (see [TerminalDatasource.setLanguage]).
  Future<void> change(AppLanguage language) async {
    if (language == store.language) return;
    store.setLanguage(language);
    await _storage.write(language);
    await _terminal.setLanguage(language);
  }
}
