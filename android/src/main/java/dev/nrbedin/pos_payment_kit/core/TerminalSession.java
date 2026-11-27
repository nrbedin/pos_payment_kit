package dev.nrbedin.pos_payment_kit.core;

import androidx.annotation.NonNull;
import androidx.annotation.Nullable;
import dev.nrbedin.pos_payment_kit.util.PosLog;
import java.util.HashMap;
import java.util.Map;

/**
 * Rules shared by every gateway, around the current {@link GatewayAdapter}:
 *
 * <ul>
 *   <li>One operation (payment or cancellation) at a time; a second one gets {@code
 *       GATEWAY_BUSY}.
 *   <li>Each operation has a timeout. When it fires, the adapter is aborted and the caller gets a
 *       timeout result.
 *   <li>Results and events always reach the caller on the scheduler thread (the main thread),
 *       exactly once. Late answers from the adapter are dropped.
 * </ul>
 *
 * <p>Not thread safe: call it only from the scheduler thread. Adapters may answer from any thread;
 * the session posts their answers to the scheduler.
 */
public final class TerminalSession {
  public static final long DEFAULT_TIMEOUT_MS = 30_000;

  /** Builds the result of an operation that ended with an error. */
  private interface Failure<T> {
    @NonNull
    T of(@NonNull ErrorCode code, @NonNull String message);
  }

  private final GatewayFactory factory;
  private final TaskScheduler scheduler;
  private final PaymentEventSink events;

  @Nullable private GatewayAdapter adapter;
  @Nullable private GatewayType gatewayType;
  @Nullable private GatewayAdapter initializing;
  @Nullable private Operation<?> current;
  private long timeoutMs = DEFAULT_TIMEOUT_MS;

  public TerminalSession(
      @NonNull GatewayFactory factory,
      @NonNull TaskScheduler scheduler,
      @NonNull PaymentEventSink events) {
    this.factory = factory;
    this.scheduler = scheduler;
    this.events = events;
  }

  /**
   * Starts {@code type} for {@code terminalId}. A gateway already running is disposed first.
   *
   * @throws PosException {@code GATEWAY_BUSY} while an operation or another initialize runs, or
   *     {@code UNKNOWN_GATEWAY}.
   */
  public void initialize(
      @NonNull GatewayType type,
      @NonNull String terminalId,
      long timeoutMs,
      @NonNull TerminalLanguage language,
      @NonNull PaymentCallback<Void> callback)
      throws PosException {
    if (current != null || initializing != null) {
      throw busy();
    }
    if (timeoutMs <= 0) {
      throw new PosException(ErrorCode.INVALID_ARGUMENT, "timeoutMs must be greater than zero");
    }
    GatewayAdapter next = factory.create(type);
    releaseAdapter();
    initializing = next;
    PosLog.i(terminalId, "Initializing " + type.getWireName() + " in " + language.getCode());
    next.initialize(
        terminalId,
        language,
        new PaymentCallback<Void>() {
          @Override
          public void onSuccess(Void value) {
            scheduler.post(() -> finishInitialize(next, type, timeoutMs, null, callback));
          }

          @Override
          public void onError(@NonNull PosException error) {
            scheduler.post(() -> finishInitialize(next, type, timeoutMs, error, callback));
          }
        });
  }

  private void finishInitialize(
      GatewayAdapter next,
      GatewayType type,
      long timeoutMs,
      @Nullable PosException error,
      PaymentCallback<Void> callback) {
    if (initializing != next) {
      return; // Disposed while initializing.
    }
    initializing = null;
    if (error != null) {
      PosLog.w(type.getWireName(), "Initialize failed: " + error.getCode());
      next.dispose();
      callback.onError(error);
      return;
    }
    adapter = next;
    gatewayType = type;
    this.timeoutMs = timeoutMs;
    callback.onSuccess(null);
  }

  /**
   * Runs a payment. Terminal messages go to the event sink, followed by a {@code finished} event.
   *
   * @throws PosException {@code NOT_INITIALIZED} or {@code GATEWAY_BUSY}.
   */
  public void pay(@NonNull PaymentRequest request, @NonNull PaymentCallback<PaymentResult> callback)
      throws PosException {
    GatewayAdapter gateway = requireIdleAdapter();
    String orderId = request.getOrderId();
    Operation<PaymentResult> operation =
        start(orderId, true, callback, PaymentResult::fromError);
    PosLog.i(orderId, "Payment started: " + request.getAmountInCents() + " cents");
    try {
      gateway.pay(
          request,
          event -> scheduler.post(() -> forwardEvent(operation, event)),
          answerOnScheduler(operation));
    } catch (RuntimeException e) {
      PosLog.e(orderId, "Adapter failed to start the payment", e);
      operation.finish(PaymentResult.failed(ErrorCode.TERMINAL_ERROR, "Terminal error"));
    }
  }

  /**
   * Cancels (voids) an approved payment.
   *
   * @throws PosException {@code NOT_INITIALIZED} or {@code GATEWAY_BUSY}.
   */
  public void cancel(
      @NonNull String transactionId, @NonNull PaymentCallback<CancellationResult> callback)
      throws PosException {
    GatewayAdapter gateway = requireIdleAdapter();
    Operation<CancellationResult> operation =
        start(transactionId, false, callback, CancellationResult::rejected);
    PosLog.i(transactionId, "Cancellation started");
    try {
      gateway.cancel(transactionId, answerOnScheduler(operation));
    } catch (RuntimeException e) {
      PosLog.e(transactionId, "Adapter failed to start the cancellation", e);
      operation.finish(CancellationResult.rejected(ErrorCode.TERMINAL_ERROR, "Terminal error"));
    }
  }

  /** Map returned by the {@code getStatus} method. */
  @NonNull
  public Map<String, Object> getStatus() {
    Map<String, Object> status = new HashMap<>();
    status.put("initialized", adapter != null);
    status.put("busy", current != null || initializing != null);
    if (gatewayType != null) {
      status.put("gateway", gatewayType.getWireName());
    }
    return status;
  }

  /** Stops the operation in progress, if any, and releases the gateway. Safe to call twice. */
  public void dispose() {
    Operation<?> operation = current;
    if (operation != null) {
      operation.abort(ErrorCode.TERMINAL_ERROR, "The terminal was disposed");
    }
    if (initializing != null) {
      initializing.dispose();
      initializing = null;
    }
    releaseAdapter();
  }

  private void releaseAdapter() {
    if (adapter != null) {
      adapter.dispose();
      adapter = null;
      gatewayType = null;
    }
  }

  private GatewayAdapter requireIdleAdapter() throws PosException {
    if (adapter == null) {
      throw new PosException(ErrorCode.NOT_INITIALIZED, "Call initialize first");
    }
    if (current != null) {
      throw busy();
    }
    return adapter;
  }

  private <T> Operation<T> start(
      String reference, boolean isPayment, PaymentCallback<T> callback, Failure<T> failure) {
    Operation<T> operation = new Operation<>(reference, isPayment, callback, failure);
    current = operation;
    operation.timer =
        scheduler.postDelayed(
            () -> {
              if (operation.isActive()) {
                PosLog.w(reference, "Timed out after " + timeoutMs + " ms");
                operation.abort(ErrorCode.TIMEOUT, "The terminal did not answer in time");
              }
            },
            timeoutMs);
    return operation;
  }

  private void forwardEvent(Operation<?> operation, PaymentEvent event) {
    if (operation.isActive()) {
      events.emit(event);
    }
  }

  private <T> PaymentCallback<T> answerOnScheduler(Operation<T> operation) {
    return new PaymentCallback<T>() {
      @Override
      public void onSuccess(@NonNull T value) {
        scheduler.post(() -> operation.finish(value));
      }

      @Override
      public void onError(@NonNull PosException error) {
        scheduler.post(() -> operation.fail(error.getCode(), error.getMessage()));
      }
    };
  }

  private static PosException busy() {
    return new PosException(ErrorCode.GATEWAY_BUSY, "Another operation is in progress");
  }

  /** One payment or cancellation. Finishes exactly once. */
  private final class Operation<T> {
    final String reference;
    final boolean isPayment;
    final PaymentCallback<T> callback;
    final Failure<T> failure;
    @Nullable TaskScheduler.Cancellable timer;

    Operation(String reference, boolean isPayment, PaymentCallback<T> callback, Failure<T> failure) {
      this.reference = reference;
      this.isPayment = isPayment;
      this.callback = callback;
      this.failure = failure;
    }

    boolean isActive() {
      return current == this;
    }

    /** Ends the operation with an error the adapter reported. */
    void fail(ErrorCode code, @Nullable String message) {
      finish(failure.of(code, message == null ? code.name() : message));
    }

    /** Ends the operation from the session side (timeout, dispose) and stops the adapter. */
    void abort(ErrorCode code, String message) {
      if (!isActive()) {
        return;
      }
      if (adapter != null) {
        adapter.abort();
      }
      fail(code, message);
    }

    void finish(T value) {
      if (!isActive()) {
        PosLog.w(reference, "Ignored a late answer from the adapter");
        return;
      }
      current = null;
      if (timer != null) {
        timer.cancel();
      }
      if (isPayment) {
        events.emit(PaymentEvent.finished(reference));
      }
      PosLog.i(reference, "Finished: " + value);
      callback.onSuccess(value);
    }
  }
}
