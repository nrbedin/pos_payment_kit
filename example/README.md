# pos_checkout_demo

Example app of the `pos_payment_kit` plugin: a POS checkout for the
fictional "Café Aurora", built with **flutter_modular 6** and **MobX**.
The gateways are simulated on the native side.

```sh
make app-run          # from the repository root, with a device connected
make app-release-apk  # release APK, signed with the debug key
```

## Structure

```
lib/app/
  app_module.dart        root module: imports CoreModule, routes
  app_widget.dart        MaterialApp.router(routerConfig: Modular.routerConfig)
  core/
    core_module.dart     exportedBinds: PosPaymentKit, TerminalDatasource
    data/                TerminalDatasource: starts the terminal once
    domain/              TerminalSettings, Gateway
    formatters/          money
  modules/checkout/      route "/"
    checkout_module.dart imports CoreModule, binds, routes
    checkout_binds.dart  void checkoutBinds(Injector i)
    data/                datasource (the only code that knows the plugin),
                         models with fromJson/toJson, repository
    domain/              entities, enums, exceptions, repository contract
    presentation/        controller (rules), MobX store (state only),
                         sealed states, page with Observer + switch
```

## Checkout flow

1. **Form:** amount, method and installments (credit only). The test amount
   chips fill in the magic amounts.
2. **Processing:** the terminal messages arrive live from the event channel
   ("Insert or tap the card", "Enter the PIN"...). `PopScope` blocks the back
   button while the payment runs.
3. **Receipt** for an approved payment, or an error screen (declined,
   timeout, terminal error, cancelled by the customer, terminal busy) with
   "Try again" and "Change payment".

The app starts the NovaPay gateway on the first payment. Choosing the
gateway comes with the settings module.

## Tests

```sh
make test-app
```

- Data: models, datasource (with a fake plugin platform) and repository.
- Controller: `fake_async` plays the NovaPay timeline second by second.
- Full app: `test/app/`, with the plugin's native side replaced through
  `PosPaymentKitPlatform.instance`. Each file pumps the app once: see
  `test/app/app_harness.dart` for why.
- `integration_test/` runs the real gateways on a device:
  `cd example && fvm flutter test integration_test`.
