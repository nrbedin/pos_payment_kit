import 'package:flutter_modular/flutter_modular.dart';

import '../../core/core_module.dart';
import 'presentation/pages/settings_page.dart';
import 'settings_binds.dart';

/// Terminal settings: gateway, terminal id and payment timeout.
class SettingsModule extends Module {
  @override
  List<Module> get imports => [CoreModule()];

  @override
  void binds(Injector i) => settingsBinds(i);

  @override
  void routes(RouteManager r) {
    r.child('/', child: (_) => const SettingsPage());
  }
}
