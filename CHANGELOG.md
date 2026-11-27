# Changelog

## 0.1.0 - 2026-11-26

First release.

### Plugin (Dart)

- `PosPaymentKit` facade: `initialize` (with `paymentTimeout`), `pay`,
  `cancel`, `getStatus`, `events` and `dispose`.
- Domain:
  - `GatewayType`, `PaymentMethod`, `PaymentRequest` (with validation);
  - sealed `PaymentResult`, `PaymentEvent` and `CancellationResult`;
  - `TerminalStatus`, `PosErrorCode` and `PosPaymentException`.
- `MethodChannelPosPaymentKit` on `dev.nrbedin/pos_payment_kit` and
  `dev.nrbedin/pos_payment_kit/events`. Native errors and malformed
  responses become `PosPaymentException`.
- The platform interface is exported from
  `pos_payment_kit_platform_interface.dart`, for fakes in tests.

### Plugin (Android, Java)

- `TerminalSession`, with the rules shared by every gateway:
  - one operation at a time (`GATEWAY_BUSY`);
  - a configurable timeout that aborts the adapter;
  - answers on the main thread, exactly once;
  - a `finished` event after each payment.
- `GatewayAdapter`, `GatewayFactory`, normalized `ErrorCode`,
  `MagicAmountRules`, `PanMasker` and `PosLog`.
- **SimPay** adapter: a simulated blocking SDK, run on a background executor.
- **NovaPay** adapter: a simulated listener SDK with live screen messages
  (in Portuguese, like a Brazilian terminal).

### Example app (`pos_checkout_demo`)

- flutter_modular 6.3.4 and MobX. `CoreModule` exports the shared
  dependencies.
- UI in Brazilian Portuguese with Flutter's localizations (`app_pt.arb`);
  code in English. Brazilian amount and date formats.
- **Checkout:** form with magic amount shortcuts, live terminal messages with
  the back button blocked, receipt or error with "Try again".
- **Transactions:** local history (shared_preferences), detail and
  cancellation.
- **Settings:** gateway, terminal id and timeout. Applying calls `dispose` and
  `initialize`; the settings are saved.

### Tooling

- Flutter 3.27.1 pinned with FVM. JDK 17 for Gradle.
- Makefile and GitHub Actions CI: format, analyze, Dart and app tests,
  JUnit, and a check that the generated code (MobX and localizations) is up
  to date.
- `docs/ADDING_A_GATEWAY.md`.

## 0.1.0-dev

- Initial plugin structure (Android, Java), FVM, Makefile, lints and CI.
