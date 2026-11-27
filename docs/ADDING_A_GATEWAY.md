# Adding a gateway

This guide adds a third gateway, called **AcmePay** here, next to SimPay and
NovaPay. A gateway is a Java adapter that wraps one SDK and translates its
types, threads and error codes into the plugin's model.

Most of the plugin does not change:

- `TerminalSession` keeps owning the rules shared by every gateway: one
  operation at a time, the timeout, the main thread and exactly one answer.
- The method and event channels stay the same.
- The Dart API stays the same, except for one new enum value.

## 1. Know the SDK

Before writing code, answer these questions about the SDK:

| Question | Why it matters |
|---|---|
| Does a call block, or answer later on a callback? | A blocking SDK needs a background executor (like `SimPayAdapter`). A callback SDK usually has its own thread (like `NovaPayAdapter`). |
| On which thread do callbacks arrive? | Any thread is fine: `TerminalSession` posts every answer to the main thread. |
| Can a call in progress be stopped? | `abort()` must stop it, so a timeout frees the terminal. |
| Which errors and decline codes exist? | Each one maps to an `ErrorCode` or to a `PaymentResult`. |
| Does it return the full card number? | The adapter must mask it with `PanMasker` before it leaves the adapter. |
| Does it send screen texts? | Each text becomes a `display` event. Set the SDK display language from the `TerminalLanguage` the adapter receives; an SDK without screen texts can ignore it (like SimPay). |

## 2. Register the gateway type

**Java**, in `android/src/main/java/dev/nrbedin/pos_payment_kit/core/GatewayType.java`:

```java
public enum GatewayType {
  SIM_PAY("simPay"),
  NOVA_PAY("novaPay"),
  ACME_PAY("acmePay");
  // ...
}
```

**Dart**, in `lib/src/domain/gateway_type.dart`. The enum name is the wire
name, so it must match:

```dart
enum GatewayType {
  simPay,
  novaPay,

  /// Short description of the SDK style.
  acmePay,
}
```

## 3. Write the adapter

Create `android/src/main/java/dev/nrbedin/pos_payment_kit/gateways/acmepay/AcmePayAdapter.java`,
implementing `GatewayAdapter`:

```java
public final class AcmePayAdapter implements GatewayAdapter {
  /** Prefix of the transaction ids, so other gateways never cancel them. */
  static final String TRANSACTION_PREFIX = "AP-";

  private final AcmeSdk sdk;

  public AcmePayAdapter(@NonNull AcmeSdk sdk) {
    this.sdk = sdk;
  }

  @Override
  public void initialize(
      @NonNull String terminalId,
      @NonNull TerminalLanguage language,
      @NonNull PaymentCallback<Void> callback) {
    // Set the SDK's display language (map TerminalLanguage to the SDK's own
    // type), then open the SDK. On success: callback.onSuccess(null).
    // On failure: callback.onError(new PosException(ErrorCode.TERMINAL_ERROR, "..."));
  }

  @Override
  public void pay(
      @NonNull PaymentRequest request,
      @NonNull PaymentEventSink events,
      @NonNull PaymentCallback<PaymentResult> callback) {
    // Start the sale. For each SDK step, emit an event:
    //   events.emit(PaymentEvent.display(request.getOrderId(), text));
    //   events.emit(PaymentEvent.cardRead(request.getOrderId(), "Chip"));
    //   events.emit(PaymentEvent.processing(request.getOrderId()));
    // At the end, call exactly once:
    //   callback.onSuccess(PaymentResult.approved(
    //       TRANSACTION_PREFIX + sdkId, authCode, brand, PanMasker.mask(pan)));
    //   or PaymentResult.declined / cancelled / timedOut / failed.
  }

  @Override
  public void cancel(
      @NonNull String transactionId, @NonNull PaymentCallback<CancellationResult> callback) {
    // Refuse ids without TRANSACTION_PREFIX with TRANSACTION_NOT_FOUND.
    // Otherwise void it and answer CancellationResult.cancelled(...) or
    // CancellationResult.rejected(ErrorCode.ALREADY_CANCELLED, ...).
  }

  @Override
  public void abort() {
    // Stop the call in progress. Answers after this are dropped by the session.
  }

  @Override
  public void dispose() {
    // Release the SDK and any thread or executor the adapter owns.
  }
}
```

### Rules for adapters

- **Never block the calling thread.** It is the main thread. Run blocking SDK
  calls on an executor that the adapter owns, and shut it down in `dispose()`.
- **Answer each call exactly once,** through its callback, from any thread.
- **A declined card is not an error.** Payment outcomes are a
  `PaymentResult`. Use `callback.onError` only when there is no outcome at
  all.
- **Map every SDK code** to `ErrorCode`. Use `INSUFFICIENT_FUNDS` or
  `DECLINED` for declines, `CANCELLED_BY_CUSTOMER` for a cancel key,
  `TERMINAL_ERROR` for reader or SDK failures. Do not add a new code unless
  the app must react to it differently; a new code also needs a value in
  Dart's `PosErrorCode`.
- **Mask the card number** with `PanMasker.mask` and never log it. Log with
  `PosLog` and the order or transaction id.
- **Do not send `finished`.** `TerminalSession` sends it after every payment.
- **Do not add a timeout.** The session's timeout calls `abort()`.

## 4. Register it in the factory

In `GatewayFactory.createDefault()`:

```java
providers.put(GatewayType.ACME_PAY, () -> new AcmePayAdapter(new AcmeSdk(...)));
```

Each `initialize` gets a new adapter from this provider, and the previous
adapter is disposed.

## 5. Test it

Use the helpers in `android/src/test/java/dev/nrbedin/pos_payment_kit/support/`:

| Helper | Use |
|---|---|
| `FakeScheduler` | A scheduler with a manual clock: `advanceBy(ms)` runs the delayed steps, so timelines and timeouts run with no waiting. |
| `DirectExecutorService` | Runs executor tasks on the calling thread, for blocking SDKs. |
| `Recorder` | A `PaymentCallback` that records answers, to check there is exactly one. |

Cover at least:

- every magic amount (`,05`, `,13`, `,66`, `,77`, approved);
- the order of the events;
- that the PAN is masked and the id has the prefix;
- Pix without card data;
- `abort()` stops events and the result;
- cancel: success, already cancelled, unknown id and another gateway's id;
- `dispose()` releases the threads;
- one test with `TerminalSession` and a timeout (see
  `NovaPayAdapterTest.withTheSession_aTimeoutAbortsTheSdkAndFreesTheTerminal`).

Add the gateway to `GatewayFactoryTest`. On the Dart side, the mappers already
read any `GatewayType` name. The integration test in
`example/integration_test/gateways_test.dart` loops over
`GatewayType.values`, so it covers the new gateway on a device with no
change.

## 6. Show it in the example app

In `example/lib/app/core/domain/terminal_settings.dart`, add the value to
`Gateway` with its label. The app uses exhaustive `switch` expressions on
`Gateway`, so the compiler points to each place that needs the new case:
the mapping to `GatewayType` in `core/data/terminal_datasource.dart` and the
description on the settings page. The settings screen lists every `Gateway`,
so the new one appears there.

## 7. Document it

- Add a row to the **Gateways** table in both READMEs: `README.md`
  (Portuguese) and `README.en.md` (English).
- If the SDK needs a permission, a service or a dependency, list it in both
  READMEs too.
- Add an entry to `CHANGELOG.md`.

Run `make check` before opening the pull request.
