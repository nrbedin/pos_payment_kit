import 'package:flutter_modular/flutter_modular.dart';

import 'data/datasources/settings_datasource.dart';
import 'data/repositories/settings_repository_impl.dart';
import 'domain/repositories/settings_repository.dart';
import 'presentation/controller/settings_controller.dart';
import 'presentation/mobx/settings_store.dart';

/// Dependencies of the settings module. `TerminalDatasource` comes from
/// `CoreModule`, so the new settings reach every module.
void settingsBinds(Injector i) {
  i.addLazySingleton<SettingsDatasource>(PosSettingsDatasource.new);
  i.addLazySingleton<SettingsRepository>(SettingsRepositoryImpl.new);
  i.addLazySingleton<SettingsStore>(SettingsStore.new);
  i.addLazySingleton<SettingsController>(SettingsController.new);
}
