package dev.nrbedin.pos_payment_kit.support;

import androidx.annotation.NonNull;
import androidx.annotation.Nullable;
import dev.nrbedin.pos_payment_kit.core.TerminalLanguage;
import dev.nrbedin.pos_payment_kit.core.CancellationResult;
import dev.nrbedin.pos_payment_kit.core.GatewayAdapter;
import dev.nrbedin.pos_payment_kit.core.PaymentCallback;
import dev.nrbedin.pos_payment_kit.core.PaymentEventSink;
import dev.nrbedin.pos_payment_kit.core.PaymentRequest;
import dev.nrbedin.pos_payment_kit.core.PaymentResult;
import dev.nrbedin.pos_payment_kit.core.PosException;

/**
 * Adapter for tests. It keeps the callbacks it gets, so the test decides when (and whether) the
 * "SDK" answers.
 */
public final class FakeAdapter implements GatewayAdapter {
  @Nullable public PosException initializeError;
  @Nullable public String terminalId;
  @Nullable public TerminalLanguage language;
  @Nullable public PaymentCallback<Void> initializeCallback;
  public boolean answerInitializeAtOnce = true;

  @Nullable public PaymentRequest lastRequest;
  @Nullable public PaymentEventSink events;
  @Nullable public PaymentCallback<PaymentResult> payCallback;
  @Nullable public String lastTransactionId;
  @Nullable public PaymentCallback<CancellationResult> cancelCallback;
  @Nullable public RuntimeException payThrows;

  public int abortCount;
  public int disposeCount;

  @Override
  public void initialize(
      @NonNull String terminalId,
      @NonNull TerminalLanguage language,
      @NonNull PaymentCallback<Void> callback) {
    this.terminalId = terminalId;
    this.language = language;
    this.initializeCallback = callback;
    if (!answerInitializeAtOnce) {
      return;
    }
    if (initializeError != null) {
      callback.onError(initializeError);
    } else {
      callback.onSuccess(null);
    }
  }

  @Override
  public void pay(
      @NonNull PaymentRequest request,
      @NonNull PaymentEventSink events,
      @NonNull PaymentCallback<PaymentResult> callback) {
    if (payThrows != null) {
      throw payThrows;
    }
    this.lastRequest = request;
    this.events = events;
    this.payCallback = callback;
  }

  @Override
  public void cancel(
      @NonNull String transactionId, @NonNull PaymentCallback<CancellationResult> callback) {
    this.lastTransactionId = transactionId;
    this.cancelCallback = callback;
  }

  @Override
  public void abort() {
    abortCount++;
  }

  @Override
  public void dispose() {
    disposeCount++;
  }
}
