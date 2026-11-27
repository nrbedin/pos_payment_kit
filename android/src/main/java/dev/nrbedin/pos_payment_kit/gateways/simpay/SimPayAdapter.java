package dev.nrbedin.pos_payment_kit.gateways.simpay;

import androidx.annotation.NonNull;
import dev.nrbedin.pos_payment_kit.core.CancellationResult;
import dev.nrbedin.pos_payment_kit.core.ErrorCode;
import dev.nrbedin.pos_payment_kit.core.GatewayAdapter;
import dev.nrbedin.pos_payment_kit.core.PaymentCallback;
import dev.nrbedin.pos_payment_kit.core.PaymentEvent;
import dev.nrbedin.pos_payment_kit.core.PaymentEventSink;
import dev.nrbedin.pos_payment_kit.core.PaymentRequest;
import dev.nrbedin.pos_payment_kit.core.PaymentResult;
import dev.nrbedin.pos_payment_kit.core.PosException;
import dev.nrbedin.pos_payment_kit.core.TerminalLanguage;
import dev.nrbedin.pos_payment_kit.gateways.simpay.SimPayFakeSdk.SaleResponse;
import dev.nrbedin.pos_payment_kit.util.PanMasker;
import dev.nrbedin.pos_payment_kit.util.PosLog;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.RejectedExecutionException;

/**
 * Adapter for the blocking {@link SimPayFakeSdk}. Each SDK call runs on {@code executor} (a single
 * background thread), never on the main thread, and its answer goes back through the callback.
 *
 * <p>SimPay has no screen messages, so the adapter sends one {@code processing} event when a sale
 * starts.
 */
public final class SimPayAdapter implements GatewayAdapter {
  /** Prefix of the transaction ids, so a SimPay id is never mixed with another gateway's. */
  static final String TRANSACTION_PREFIX = "SP-";

  private final SimPayFakeSdk sdk;
  private final ExecutorService executor;

  public SimPayAdapter(@NonNull SimPayFakeSdk sdk, @NonNull ExecutorService executor) {
    this.sdk = sdk;
    this.executor = executor;
  }

  /** SimPay has no screen texts, so {@code language} is not used. */
  @Override
  public void initialize(
      @NonNull String terminalId,
      @NonNull TerminalLanguage language,
      @NonNull PaymentCallback<Void> callback) {
    run(
        callback,
        () -> {
          try {
            sdk.open(terminalId);
            callback.onSuccess(null);
          } catch (SimPayFakeSdk.SimPayException e) {
            callback.onError(new PosException(ErrorCode.TERMINAL_ERROR, e.getMessage()));
          }
        });
  }

  @Override
  public void pay(
      @NonNull PaymentRequest request,
      @NonNull PaymentEventSink events,
      @NonNull PaymentCallback<PaymentResult> callback) {
    run(
        callback,
        () -> {
          events.emit(PaymentEvent.processing(request.getOrderId()));
          SaleResponse response;
          try {
            response =
                sdk.sale(
                    request.getAmountInCents(),
                    productOf(request),
                    request.getInstallments());
          } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
            callback.onError(new PosException(ErrorCode.TERMINAL_ERROR, "Payment interrupted"));
            return;
          }
          PosLog.i(request.getOrderId(), "SimPay response code " + response.responseCode);
          callback.onSuccess(toResult(response));
        });
  }

  @Override
  public void cancel(
      @NonNull String transactionId, @NonNull PaymentCallback<CancellationResult> callback) {
    run(
        callback,
        () -> {
          if (!transactionId.startsWith(TRANSACTION_PREFIX)) {
            callback.onSuccess(
                CancellationResult.rejected(
                    ErrorCode.TRANSACTION_NOT_FOUND, "Not a SimPay transaction"));
            return;
          }
          int code;
          try {
            code = sdk.voidSale(transactionId.substring(TRANSACTION_PREFIX.length()));
          } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
            callback.onError(
                new PosException(ErrorCode.TERMINAL_ERROR, "Cancellation interrupted"));
            return;
          }
          PosLog.i(transactionId, "SimPay void response code " + code);
          callback.onSuccess(toCancellation(code));
        });
  }

  @Override
  public void abort() {
    sdk.abort();
  }

  @Override
  public void dispose() {
    sdk.close();
    executor.shutdownNow();
  }

  /** Runs {@code task} on the executor; reports an error if the executor is already shut down. */
  private void run(PaymentCallback<?> callback, Runnable task) {
    try {
      executor.execute(task);
    } catch (RejectedExecutionException e) {
      callback.onError(new PosException(ErrorCode.NOT_INITIALIZED, "SimPay was disposed"));
    }
  }

  private static int productOf(PaymentRequest request) {
    switch (request.getMethod()) {
      case CREDIT:
        return SimPayFakeSdk.PRODUCT_CREDIT;
      case DEBIT:
        return SimPayFakeSdk.PRODUCT_DEBIT;
      case VOUCHER:
        return SimPayFakeSdk.PRODUCT_VOUCHER;
      case PIX:
      default:
        return SimPayFakeSdk.PRODUCT_PIX;
    }
  }

  /** Turns a SimPay response code into the plugin's result. The PAN is masked here. */
  static PaymentResult toResult(SaleResponse response) {
    switch (response.responseCode) {
      case SimPayFakeSdk.RC_APPROVED:
        return PaymentResult.approved(
            TRANSACTION_PREFIX + response.nsu,
            response.authCode == null ? "" : response.authCode,
            response.brand,
            PanMasker.mask(response.pan));
      case SimPayFakeSdk.RC_INSUFFICIENT_FUNDS:
        return PaymentResult.declined(ErrorCode.INSUFFICIENT_FUNDS, "Insufficient funds");
      case SimPayFakeSdk.RC_CANCELLED_BY_USER:
        return PaymentResult.cancelled("Cancelled by the customer");
      case SimPayFakeSdk.RC_NO_ANSWER:
        return PaymentResult.timedOut("The gateway did not answer");
      case SimPayFakeSdk.RC_TERMINAL_FAILURE:
        return PaymentResult.failed(ErrorCode.TERMINAL_ERROR, "Terminal error");
      default:
        return PaymentResult.failed(
            ErrorCode.TERMINAL_ERROR, "Unexpected SimPay code " + response.responseCode);
    }
  }

  static CancellationResult toCancellation(int code) {
    switch (code) {
      case SimPayFakeSdk.RC_APPROVED:
        return CancellationResult.cancelled("Transaction cancelled");
      case SimPayFakeSdk.RC_NOT_FOUND:
        return CancellationResult.rejected(
            ErrorCode.TRANSACTION_NOT_FOUND, "Transaction not found");
      case SimPayFakeSdk.RC_ALREADY_VOIDED:
        return CancellationResult.rejected(
            ErrorCode.ALREADY_CANCELLED, "Transaction already cancelled");
      default:
        return CancellationResult.rejected(
            ErrorCode.TERMINAL_ERROR, "Unexpected SimPay code " + code);
    }
  }
}
