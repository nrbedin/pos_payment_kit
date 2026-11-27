import 'package:mobx/mobx.dart';

import '../domain/app_language.dart';

part 'language_store.g.dart';

/// Observable language of the app. `AppWidget` watches it, so a change
/// redraws the whole app at once.
class LanguageStore = LanguageStoreBase with _$LanguageStore;

/// Base of [LanguageStore], used by mobx_codegen.
abstract class LanguageStoreBase with Store {
  /// Language in use.
  @observable
  AppLanguage language = AppLanguage.fallback;

  @action
  void setLanguage(AppLanguage value) => language = value;
}
