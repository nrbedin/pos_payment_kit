package dev.nrbedin.pos_payment_kit.core;

import androidx.annotation.NonNull;

/**
 * Common interface of every gateway. Each adapter wraps one SDK and turns its types, threads and
 * error codes into the plugin's own.
 *
 * <p>Rules for adapters:
 *
 * <ul>
 *   <li>Never block the calling thread: it is the main thread.
 *   <li>Report each call through its callback, from any thread. {@link TerminalSession} moves it
 *       to the main thread.
 *   <li>Map SDK errors to {@link ErrorCode}. Payment outcomes (declined, cancelled...) are a
 *       {@link PaymentResult}, not an error.
 *   <li>Never send or log a full card number.
 * </ul>
 */
public interface GatewayAdapter {
  /**
   * Opens the SDK for {@code terminalId}. The terminal shows its texts to the customer in {@code
   * language}; an SDK without screen texts can ignore it.
   */
  void initialize(
      @NonNull String terminalId,
      @NonNull TerminalLanguage language,
      @NonNull PaymentCallback<Void> callback);

  /** Runs a payment. Screen messages go to {@code events}. */
  void pay(
      @NonNull PaymentRequest request,
      @NonNull PaymentEventSink events,
      @NonNull PaymentCallback<PaymentResult> callback);

  /** Cancels (voids) the approved payment {@code transactionId}. */
  void cancel(@NonNull String transactionId, @NonNull PaymentCallback<CancellationResult> callback);

  /**
   * Stops the operation in progress, if any, after a timeout or a dispose. The adapter may still
   * call the callback; the session ignores it.
   */
  void abort();

  /** Releases the SDK and any threads. The adapter is not used after this. */
  void dispose();
}
