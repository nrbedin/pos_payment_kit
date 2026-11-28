import 'package:flutter_modular/flutter_modular.dart';

import 'core/core_module.dart';
import 'modules/checkout/checkout_module.dart';
import 'modules/settings/settings_module.dart';
import 'modules/splash/presentation/pages/splash_page.dart';
import 'modules/transactions/transactions_module.dart';

/// Root module: shared dependencies and the route of each feature module.
class AppModule extends Module {
  @override
  List<Module> get imports => [CoreModule()];

  @override
  void routes(RouteManager r) {
    r
      ..child(
        '/splash',
        child: (_) => SplashPage(onFinished: () => Modular.to.navigate('/')),
        transition: TransitionType.noTransition,
      )
      ..module('/', module: CheckoutModule())
      ..module('/transactions', module: TransactionsModule())
      ..module('/settings', module: SettingsModule());
  }
}
