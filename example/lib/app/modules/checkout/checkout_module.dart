import 'package:flutter_modular/flutter_modular.dart';

import '../../core/core_module.dart';
import 'checkout_binds.dart';
import 'presentation/pages/checkout_page.dart';

/// Payment module: form, live terminal messages, receipt or error.
class CheckoutModule extends Module {
  @override
  List<Module> get imports => [CoreModule()];

  @override
  void binds(Injector i) => checkoutBinds(i);

  @override
  void routes(RouteManager r) {
    r.child('/', child: (_) => const CheckoutPage());
  }
}
