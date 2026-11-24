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
