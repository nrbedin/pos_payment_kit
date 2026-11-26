# pos_payment_kit

[![CI](https://github.com/nrbedin/pos_payment_kit/actions/workflows/ci.yml/badge.svg)](https://github.com/nrbedin/pos_payment_kit/actions/workflows/ci.yml)

A Flutter plugin (Android, Java) that gives an app **one payment API** for
Android POS terminals. Each acquirer or terminal is a native adapter that you
pick by configuration, so the Flutter app never knows which SDK runs below it.

> **Work in progress.** This is a portfolio project. The gateways are
> fictional and simulated: no real acquirer, terminal or proprietary SDK is used.

## Planned features

- `MethodChannel` for commands (`initialize`, `pay`, `cancel`, `getStatus`,
  `dispose`) and `EventChannel` for live terminal messages.
- Two simulated gateways with different SDK styles: `SimPay` (blocking calls,
  run on an executor) and `NovaPay` (callbacks with screen messages).
- Deterministic "magic amounts" (decided by the cents) to test approved,
  declined, timeout, terminal error and cancelled results.
- Example app (`example/`, `pos_checkout_demo`) built with flutter_modular 6
  and MobX.

## Usage

```dart
final kit = PosPaymentKit();

await kit.initialize(gateway: GatewayType.novaPay, terminalId: 'T-01');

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
  case PaymentApproved(:final transactionId):
    print('Approved: $transactionId');
  case PaymentDeclined(:final errorCode):
    print('Declined: ${errorCode.code}');
  case PaymentCancelled():
  case PaymentTimedOut():
  case PaymentFailed():
    print('Not approved: $result');
}

await subscription.cancel();
```

Commands that fail before they get a result (not initialized, gateway busy,
invalid response) throw a `PosPaymentException` with a normalized
`PosErrorCode`.

## Gateways

| Gateway | SDK style (simulated) | Status |
|---|---|---|
| `simPay` | Blocking calls with numeric response codes. The adapter runs them on a background thread. | Available |
| `novaPay` | Callbacks from its own thread, with screen messages ("Insert or tap the card", "Enter the PIN", "Remove the card"). The adapter only translates them. | Available |

## Magic amounts

The simulated gateways pick the outcome from the cents of the amount, like
test cards in a sandbox:

| Cents | Outcome |
|---|---|
| `,05` | Declined: insufficient funds |
| `,13` | The terminal never answers; the payment ends with a timeout |
| `,66` | Terminal error |
| `,77` | Cancelled by the customer |
| any other | Approved |

## Channel contract

- MethodChannel: `dev.nrbedin/pos_payment_kit`
- EventChannel: `dev.nrbedin/pos_payment_kit/events`

| Method | Arguments | Returns |
|---|---|---|
| `initialize` | `{gateway, terminalId, timeoutMs?}` | `null` or `PlatformException(code)` |
| `pay` | `{amountInCents, method, installments, orderId}` | `{status, transactionId?, authorizationCode?, cardBrand?, maskedPan?, errorCode?, message?}` |
| `cancel` | `{transactionId}` | `{status, errorCode?, message?}` |
| `getStatus` | none | `{initialized, gateway?, busy}` |
| `dispose` | none | `null` |

- `gateway`: `simPay` or `novaPay`. Calling `initialize` again replaces the
  gateway in use.
- `timeoutMs`: how long a payment or cancellation can take before it ends
  with a timeout (default 30 000). The native side owns this timer.
- Only one payment or cancellation runs at a time; another call gets
  `GATEWAY_BUSY`.
- `method`: `credit`, `debit`, `voucher` or `pix`.
- `pay` status: `approved`, `declined`, `cancelled`, `timedOut` or `failed`.
- `cancel` status: `cancelled` or `rejected`. `cancel` voids an approved
  payment; it does not stop a payment in progress.
- Event: `{type, message?, orderId?, timestamp}`, where `type` is `display`,
  `processing`, `cardRead` or `finished` and `timestamp` is in milliseconds
  since the epoch.
- Error codes (`PlatformException.code` and `errorCode`): `NOT_INITIALIZED`,
  `INVALID_ARGUMENT`, `UNKNOWN_GATEWAY`, `GATEWAY_BUSY`, `DECLINED`,
  `INSUFFICIENT_FUNDS`, `TIMEOUT`, `TERMINAL_ERROR`, `CANCELLED_BY_CUSTOMER`,
  `TRANSACTION_NOT_FOUND`, `ALREADY_CANCELLED`. Any other code becomes
  `UNKNOWN` in Dart, and a response in an unexpected format becomes
  `INVALID_RESPONSE`.

## Development

The Flutter version is pinned in `.fvmrc` and used through
[FVM](https://fvm.app). The Android build needs JDK 17
(`brew install openjdk@17`).

```sh
make setup   # install the pinned Flutter and get dependencies
make check   # format, analyze and run all tests (what CI runs)
make         # list all commands
```

## License

[MIT](LICENSE)
