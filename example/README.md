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
    core_module.dart     exportedBinds: PosPaymentKit, TerminalDatasource,
                         TransactionsLocalDatasource
    data/                TerminalDatasource: starts the terminal once;
                         TransactionsLocalDatasource: history in
                         shared_preferences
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
  modules/transactions/  routes "/transactions/" and "/transactions/:id"
                         (same layers as checkout)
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

Every approved payment is saved in the local history.

## Transactions flow

1. **History** (`/transactions/`, the receipt icon on the checkout screen):
   approved payments, newest first, with their status.
2. **Detail** (`/transactions/:id`): every field of the receipt and
   "Cancel transaction", with a confirmation dialog.
3. **Cancellation:** the plugin's `cancel` runs on the terminal. While it
   runs, the back button is blocked; then the screen shows "Transaction
   cancelled" or why it was refused (not found, already cancelled, busy,
   timeout, terminal error). The history keeps the new status.

The simulated terminals keep their transactions in memory, so a payment
from an earlier app session is "not found" on the terminal.

The app starts the NovaPay gateway on the first payment. Choosing the
gateway comes with the settings module.

## Tests

```sh
make test-app
```

- Data: models, datasources (with a fake plugin platform and mocked
  shared_preferences) and repositories.
- Controllers: `fake_async` plays the NovaPay timeline second by second;
  the cancellation states are checked step by step.
- Full app: `test/app/`, with the plugin's native side replaced through
  `PosPaymentKitPlatform.instance`. Each file pumps the app once: see
  `test/app/app_harness.dart` for why.
- `integration_test/` runs the real gateways on a device:
  `cd example && fvm flutter test integration_test`.
