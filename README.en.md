# pos_payment_kit

🇧🇷 [Português](README.md) · 🇺🇸 English

[![CI](https://github.com/nrbedin/pos_payment_kit/actions/workflows/ci.yml/badge.svg)](https://github.com/nrbedin/pos_payment_kit/actions/workflows/ci.yml)

A Flutter plugin (Android, Java) that gives an app **one payment API** for
Android POS terminals. Each acquirer or terminal is a native adapter that you
pick by configuration, so the Flutter app never knows which SDK runs below it.

> This is a portfolio project. The gateways are fictional and simulated: no
> real acquirer, terminal or proprietary SDK is used. The store in the example
> app ("Café Aurora") is fictional too.

<p>
  <img src="docs/screenshots/splash.png" alt="Splash" width="160">
  <img src="docs/screenshots/light-form.png" alt="Payment form" width="160">
  <img src="docs/screenshots/light-processing.png" alt="Live terminal messages" width="160">
  <img src="docs/screenshots/light-receipt.png" alt="Receipt" width="160">
  <img src="docs/screenshots/dark-form.png" alt="Form in the dark theme" width="160">
</p>

## Features

- **One Dart API:** `initialize`, `pay`, `cancel`, `getStatus`, `events` and
  `dispose`, with sealed result and event types.
- **Swappable native adapters:** two simulated gateways with opposite SDK
  styles, to show the normalization:
  - **SimPay** has a blocking SDK, which the adapter runs on a background thread.
  - **NovaPay** has a listener SDK with live screen messages.
- **Live terminal messages** through an `EventChannel` ("Insira ou aproxime
  o cartão", "Digite a senha", "Retire o cartão"...), in the language passed
  to `initialize`: Brazilian Portuguese (the default) or English.
- **Shared native rules**, the same for every gateway:
  - one operation at a time;
  - a configurable timeout that aborts the SDK;
  - results always on the main thread and delivered once;
  - normalized error codes;
  - card numbers masked before they leave the adapter.
- **Magic amounts:** the cents of the amount pick the outcome, like test cards
  in a sandbox.
- **Example app** (`example/`, `pos_checkout_demo`) with **flutter_modular 6**
  and **MobX**: checkout, transaction history with cancellation, and terminal
  settings.

## Architecture

```mermaid
flowchart LR
  subgraph App["Flutter app"]
    UI["Pages + MobX stores"] --> Repo["Repositories"]
    Repo --> DS["Datasources<br/>(the only code that knows the plugin)"]
  end

  subgraph Dart["pos_payment_kit (Dart)"]
    Facade["PosPaymentKit"] --> Platform["PosPaymentKitPlatform"]
    Platform --> MC["MethodChannelPosPaymentKit"]
  end

  subgraph Android["pos_payment_kit (Android, Java)"]
    Plugin["PosPaymentKitPlugin"] --> Session["TerminalSession<br/>busy · timeout · main thread"]
    Session --> Factory["GatewayFactory"]
    Factory --> SimPay["SimPayAdapter"]
    Factory --> NovaPay["NovaPayAdapter"]
    SimPay --> SimSdk["SimPayFakeSdk<br/>(blocking)"]
    NovaPay --> NovaSdk["NovaPayFakeSdk<br/>(listener)"]
  end

  DS --> Facade
  MC -- "MethodChannel<br/>dev.nrbedin/pos_payment_kit" --> Plugin
  Plugin -- "EventChannel<br/>dev.nrbedin/pos_payment_kit/events" --> MC
```

- **Dart:** the facade talks to a platform interface
  (`plugin_platform_interface`), so tests can replace the native side with a
  fake. Mappers turn channel maps into domain objects; a malformed response
  becomes `INVALID_RESPONSE`.
- **Android:** `TerminalSession` holds the rules shared by every gateway.
  Each adapter only translates its SDK: types, threads and error codes.
  Adding a gateway does not change the session, the channel or the Dart code:
  see [docs/ADDING_A_GATEWAY.md](docs/ADDING_A_GATEWAY.md).

### Layers of the example app

Every module of the app (`checkout`, `transactions`, `settings`) has the
same three layers, and dependencies always point at the domain:

```mermaid
flowchart LR
  subgraph P["presentation"]
    Page["Page<br/>(Observer + switch)"] --> Ctrl["Controller<br/>(screen rules)"]
    Ctrl --> Store["MobX store<br/>(state only)"]
  end
  subgraph D["domain"]
    Entities["Entities, enums,<br/>exceptions"]
    Contract["Repository contract"]
  end
  subgraph DA["data"]
    Impl["Repository impl"] --> Source["Datasource"]
    Source --> Models["Models<br/>(fromJson/toJson)"]
  end
  Ctrl --> Contract
  Impl -. implements .-> Contract
  Source --> Plugin["pos_payment_kit"]
```

- **domain** imports nothing from outside itself: no Flutter, no MobX, no
  plugin. Entities, error enums and the repository contract.
- **data** implements the contract. Only the datasource knows the plugin;
  the models turn the plugin's and shared_preferences' types into entities.
- **presentation** depends only on the contract. The controller holds the
  rules, the MobX store holds the state (`sealed` states), and the page
  draws each state with a `switch`. Texts live in `*_texts.dart` and the
  `.arb` files: the domain returns enums, never texts.
- **Injection:** each flutter_modular module registers its binds; the
  `CoreModule` exports what is shared (the terminal, storage, language).
  Tests replace the plugin's native side with a fake and test each layer on
  its own, plus the whole app.

### A NovaPay payment

```mermaid
sequenceDiagram
  autonumber
  participant UI as Flutter UI
  participant Kit as PosPaymentKit
  participant Plugin as PosPaymentKitPlugin
  participant Session as TerminalSession
  participant Adapter as NovaPayAdapter
  participant SDK as NovaPayFakeSdk

  UI->>Kit: events.listen()
  UI->>Kit: pay(PaymentRequest)
  Kit->>Plugin: MethodChannel "pay"
  Plugin->>Session: pay(request)
  Session->>Session: busy = true, start timeout
  Session->>Adapter: pay(request, events, callback)
  Adapter->>SDK: startTransaction(listener)
  SDK-->>Adapter: onDisplayMessage("Insira ou aproxime o cartão")
  Adapter-->>Session: display event (SDK thread)
  Session-->>Plugin: post to the main thread
  Plugin-->>UI: EventChannel {type: display}
  SDK-->>Adapter: onCardDetected, "Digite a senha", onAuthorizing...
  Adapter-->>UI: cardRead / display / processing events
  SDK-->>Adapter: onApproved(receipt with full PAN)
  Adapter-->>Session: PaymentResult.approved(masked PAN)
  Session->>Session: busy = false, cancel timeout
  Session-->>Plugin: finished event, then the result (main thread)
  Plugin-->>Kit: {status: approved, transactionId, maskedPan...}
  Kit-->>UI: PaymentApproved
```

If the terminal does not answer in time (a `,13` amount), the session's
timeout fires: it calls `abort()` on the adapter, returns `timedOut`, and
drops any late answer from the SDK.

## Usage

```dart
final kit = PosPaymentKit();

await kit.initialize(
  gateway: GatewayType.novaPay,
  terminalId: 'AURORA-01',
  paymentTimeout: const Duration(seconds: 30), // the default
  language: TerminalLanguage.english, // terminal texts; pt-BR by default
);

final subscription = kit.events.listen((event) {
  if (event is PaymentDisplayMessage) print(event.message);
});

final result = await kit.pay(PaymentRequest(
  amountInCents: 2590,
  method: PaymentMethod.credit,
  installments: 2,
  orderId: 'order-42',
));

switch (result) {
  case PaymentApproved(:final transactionId, :final maskedPan):
    print('Approved: $transactionId ($maskedPan)');
  case PaymentDeclined(:final errorCode):
    print('Declined: ${errorCode.code}');
  case PaymentCancelled():
  case PaymentTimedOut():
  case PaymentFailed():
    print('Not approved: $result');
}

await subscription.cancel();
```

- A payment outcome, including a declined card, is a `PaymentResult`. A
  command that fails before it gets a result (not initialized, gateway busy,
  invalid response) throws a `PosPaymentException` with a normalized
  `PosErrorCode`.
- `cancel(transactionId)` voids an approved payment and returns a
  `CancellationResult` (succeeded or rejected with a code).
- Calling `initialize` again replaces the gateway in use. `dispose` stops it.

## Gateways

| Gateway | SDK style (simulated) | Threads | Terminal messages |
|---|---|---|---|
| `simPay` | Blocking calls with numeric response codes (`51` insufficient funds, `96` failure...) | The adapter runs each call on a single background executor | One `processing` event |
| `novaPay` | Listener callbacks with its own types (`NovaError`, decline reasons, receipts) | The SDK answers from its own thread; the adapter needs none | Live screen texts with realistic delays |

## Magic amounts

The simulated gateways pick the outcome from the cents of the amount:

| Cents | Outcome | Dart result |
|---|---|---|
| `,05` | Declined: insufficient funds | `PaymentDeclined(INSUFFICIENT_FUNDS)` |
| `,13` | The terminal never answers | `PaymentTimedOut` (after `paymentTimeout`) |
| `,66` | Terminal error | `PaymentFailed(TERMINAL_ERROR)` |
| `,77` | Cancelled by the customer | `PaymentCancelled` |
| any other | Approved | `PaymentApproved` |

## Channel contract

- MethodChannel: `dev.nrbedin/pos_payment_kit`
- EventChannel: `dev.nrbedin/pos_payment_kit/events`

| Method | Arguments | Returns |
|---|---|---|
| `initialize` | `{gateway, terminalId, timeoutMs?, language?}` | `null` or `PlatformException(code)` |
| `pay` | `{amountInCents, method, installments, orderId}` | `{status, transactionId?, authorizationCode?, cardBrand?, maskedPan?, errorCode?, message?}` |
| `cancel` | `{transactionId}` | `{status, errorCode?, message?}` |
| `getStatus` | none | `{initialized, gateway?, busy}` |
| `dispose` | none | `null` |

- `gateway`: `simPay` or `novaPay`.
- `timeoutMs`: how long a payment or cancellation can take before it ends
  with a timeout (default 30 000). The native side owns this timer.
- `language`: language of the texts the terminal shows to the customer,
  `pt-BR` (default) or `en`. It changes only the display texts, never the
  amounts, the currency or the codes. To change it, call `initialize`
  again.
- Only one payment or cancellation runs at a time; another call gets
  `GATEWAY_BUSY`.
- `method`: `credit`, `debit`, `voucher` or `pix`. Only `credit` accepts
  more than one installment (up to 12).
- `pay` status: `approved`, `declined`, `cancelled`, `timedOut` or `failed`.
- `cancel` status: `cancelled` or `rejected`. `cancel` voids an approved
  payment; it does not stop a payment in progress.
- Event: `{type, message?, orderId?, timestamp}`:
  - `type` is `display`, `processing`, `cardRead` or `finished`;
  - `timestamp` is in milliseconds since the epoch.
  - Every payment ends with a `finished` event.
- Error codes (`PlatformException.code` and `errorCode`):
  `NOT_INITIALIZED`, `INVALID_ARGUMENT`, `UNKNOWN_GATEWAY`, `GATEWAY_BUSY`,
  `DECLINED`, `INSUFFICIENT_FUNDS`, `TIMEOUT`, `TERMINAL_ERROR`,
  `CANCELLED_BY_CUSTOMER`, `TRANSACTION_NOT_FOUND`, `ALREADY_CANCELLED`.
  - In Dart, any other code becomes `UNKNOWN`, and the original code stays
    in `rawCode`.
  - A response in an unexpected format becomes `INVALID_RESPONSE`.

## Native rules

- Nothing blocks the main thread. Results and events always go back to Dart
  on the main thread.
- Each operation gets exactly one answer. A late answer after a timeout or a
  `dispose` is dropped.
- Logs use the tag `PosPaymentKit` and the order, transaction or terminal id
  (`adb logcat -s PosPaymentKit`).
- The full card number never leaves the adapter, not even in logs. Only
  `**** **** **** 1234` reaches Dart.
- Transaction ids carry the gateway prefix (`SP-`, `NP-`), so one gateway
  never cancels another's transaction.

## Example app

`example/` (`pos_checkout_demo`) is a POS checkout for "Café Aurora", built
with flutter_modular 6 and MobX. Only the `data/` layer of each module knows
the plugin. The code is in English. The UI is in **Portuguese or English**
(Flutter's localizations, `lib/l10n/app_pt.arb` and `app_en.arb`), with a
language button at the top of the checkout screen. The amounts are always
in reais. See [example/README.en.md](example/README.en.md) for its structure and
flows:

- **Checkout:** amount, method, installments and magic amount shortcuts. The
  terminal messages show live, and the back button is blocked during the
  payment. The result is a receipt, or an error screen with "Try again".
- **Transactions:** local history (shared_preferences), detail, and
  "Cancel transaction" through the plugin.
- **Settings:** pick the gateway, the terminal id and the timeout. Applying
  calls `dispose` and `initialize`, and shows the terminal state.
- **Language:** switching it redraws the app and restarts the terminal with
  the same language, so its screen texts match the UI.
- **Theme:** light, dark or the same as the phone, from the theme button at
  the top of the checkout screen. The choice is saved.

```sh
make app-run          # with a device or emulator connected
make app-release-apk  # release APK (signed with the debug key)
```

## Tests

| Where | What | Count |
|---|---|---|
| `test/` | Dart: domain, mappers, method and event channels (mocked native side), facade (fake platform) | 54 |
| `android/src/test/` | JUnit 4: session rules (fake scheduler with a manual clock), DTOs, factory, magic amounts, PAN masking, both adapters and fake SDKs, plugin method calls, terminal language | 80 |
| `example/test/` | App: models, datasources, repositories, controllers (`fake_async`), full flows with a fake plugin platform, both languages, splash, theme | 93 |
| `example/integration_test/` | Both real gateways end to end, on a device | — |

```sh
make check                                           # everything CI runs
cd example && fvm flutter test integration_test      # needs a device
```

## Development

The Flutter version (3.27.1) is pinned in `.fvmrc` and used through
[FVM](https://fvm.app). The Android build needs JDK 17
(`brew install openjdk@17`).

```sh
make setup          # install the pinned Flutter and get dependencies
make check          # format, analyze, Dart tests, app tests, JUnit
make codegen        # regenerate the MobX code and the localizations (committed)
make                # list all commands
```

CI (GitHub Actions) reads the Flutter version from `.fvmrc` and runs
`make deps`, `make check-codegen` and `make check`.

- **Plugin:** Java 17, AGP 8.7.3.
- **Example app:** Gradle 8.10.2, Kotlin 2.2.0.

## Author

**Naiara Bedin**: software developer.

- Portfolio: [nrbedin.github.io](https://nrbedin.github.io)
- LinkedIn: [linkedin.com/in/naiara-bedin](https://www.linkedin.com/in/naiara-bedin)
- GitHub: [@nrbedin](https://github.com/nrbedin)

Another project: [pix_brcode](https://github.com/nrbedin/pix_brcode), Pix BR
Code generation and parsing in Dart.

## License

[MIT](LICENSE)
