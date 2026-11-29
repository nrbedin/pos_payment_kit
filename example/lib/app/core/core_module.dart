import 'package:flutter_modular/flutter_modular.dart';
import 'package:pos_payment_kit/pos_payment_kit.dart';

import 'data/app_language_storage.dart';
import 'data/app_theme_storage.dart';
import 'data/terminal_datasource.dart';
import 'data/terminal_settings_storage.dart';
import 'data/transactions_local_datasource.dart';
import 'language/language_controller.dart';
import 'language/language_store.dart';
import 'theme/theme_controller.dart';
import 'theme/theme_store.dart';

/// Dependencies shared by every feature module.
///
/// Feature modules list it in `imports` and see only what [exportedBinds]
/// registers. Modular creates the imported injector once per module type,
/// so every module gets the same [PosPaymentKit], [TerminalDatasource] and
/// [TransactionsLocalDatasource] (the checkout writes the history, the
/// transactions module reads it).
///
/// Tests replace the native side with `PosPaymentKitPlatform.instance`, not
/// here: [PosPaymentKit] reads the platform on every call.
class CoreModule extends Module {
  @override
  void exportedBinds(Injector i) {
    // A closure, not PosPaymentKit.new: the injector must not try to fill
    // the optional `platform` parameter.
    i.addSingleton<PosPaymentKit>(() => PosPaymentKit());
    i.addSingleton<TerminalSettingsStorage>(TerminalSettingsStorage.new);
    i.addSingleton<AppLanguageStorage>(AppLanguageStorage.new);
    i.addSingleton<TerminalDatasource>(TerminalDatasource.new);
    i.addSingleton<TransactionsLocalDatasource>(
        TransactionsLocalDatasource.new);
    i.addSingleton<LanguageStore>(LanguageStore.new);
    i.addSingleton<LanguageController>(LanguageController.new);
    i.addSingleton<AppThemeStorage>(AppThemeStorage.new);
    i.addSingleton<ThemeStore>(ThemeStore.new);
    i.addSingleton<ThemeController>(ThemeController.new);
  }
}
