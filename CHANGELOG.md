# Changelog

## 0.1.1 - 2026-11-29

### Example app

- Theme button next to the language button: light, dark or the same as
  the phone (the default). The choice is saved.

### Docs

- Screenshots of the example app and a section on its layers
  (presentation, domain, data) in the README.

## 0.1.0 - 2026-11-28

First release.

### Plugin (Dart)

- `PosPaymentKit` facade: `initialize` (with `paymentTimeout` and the
  terminal display `language`, `pt-BR` or `en`), `pay`,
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
- **NovaPay** adapter: a simulated listener SDK with live screen messages in
  Portuguese or English (`TerminalLanguage`, mapped to the SDK's own
  `DisplayLanguage`).

### Example app (`pos_checkout_demo`)

- flutter_modular 6.3.4 and MobX. `CoreModule` exports the shared
  dependencies.
- UI in Portuguese or English with Flutter's localizations (`app_pt.arb`,
  `app_en.arb`); code in English. A language button switches the app and
  the terminal display; the choice is saved. Amounts are always in reais,
  with the separators of the language.
- **Checkout:** form with magic amount shortcuts, live terminal messages with
  the back button blocked, receipt or error with "Try again".
- **Transactions:** local history (shared_preferences), detail and
  cancellation.
- **Settings:** gateway, terminal id and timeout. Applying calls `dispose` and
  `initialize`; the settings are saved.
- Brand icon and splash (the nrbedin mark, a card with contactless waves):
  adaptive icon with a themed (monochrome) layer, Android 12+ splash and the
  older splash, all vectors generated from `example/brand/draw.py`
  (`make app-brand`). Palette: petrol, lime, deep petrol and mist, also
  in the Material theme (gradient amount and receipt cards, payment method
  cards with icons, lime terminal display, `SuccessColors` for approved).
- Animated splash in Flutter (`/splash`): it continues the native splash
  (the logo with no background) with the card tapping the reader, pulsing
  contactless waves and the app name, then opens the checkout. Respects "remove animations".

### Tooling

- Flutter 3.27.1 pinned with FVM. JDK 17 for Gradle.
- Makefile and GitHub Actions CI: format, analyze, Dart and app tests,
  JUnit, and a check that the generated code (MobX and localizations) is up
  to date.
- `docs/ADDING_A_GATEWAY.md`.

## 0.1.0-dev

- Initial plugin structure (Android, Java), FVM, Makefile, lints and CI.
