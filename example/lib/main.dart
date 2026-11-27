// Example app of the pos_payment_kit plugin: a POS checkout for the
// fictional "Café Aurora", built with flutter_modular 6 and MobX.
//
// Only the data layer of each module knows the plugin. The gateways are
// simulated on the native side; see the README for the magic amounts.

import 'package:flutter/material.dart';
import 'package:flutter_modular/flutter_modular.dart';

import 'app/app_module.dart';
import 'app/app_widget.dart';

void main() {
  // The animated splash opens the app; tests start straight at "/".
  Modular.setInitialRoute('/splash');
  runApp(ModularApp(module: AppModule(), child: const AppWidget()));
}
