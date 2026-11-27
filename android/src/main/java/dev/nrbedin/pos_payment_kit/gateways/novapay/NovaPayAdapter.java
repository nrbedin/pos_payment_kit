package dev.nrbedin.pos_payment_kit.gateways.novapay;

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
import dev.nrbedin.pos_payment_kit.gateways.novapay.NovaPayFakeSdk.NovaError;
import dev.nrbedin.pos_payment_kit.gateways.novapay.NovaPayFakeSdk.Receipt;
import dev.nrbedin.pos_payment_kit.gateways.novapay.NovaPayFakeSdk.TxnType;
import dev.nrbedin.pos_payment_kit.util.PanMasker;
import dev.nrbedin.pos_payment_kit.util.PosLog;

/**
 * Adapter for the listener-based {@link NovaPayFakeSdk}. The SDK never blocks and already runs on
 * its own thread, so the adapter only translates: each listener call becomes a {@link
 * PaymentEvent} or the final {@link PaymentResult}.
 */
public final class NovaPayAdapter implements GatewayAdapter {
  /** Prefix of the transaction ids, so a NovaPay id is never mixed with another gateway's. */
  static final String TRANSACTION_PREFIX = "NP-";

  private final NovaPayFakeSdk sdk;

  public NovaPayAdapter(@NonNull NovaPayFakeSdk sdk) {
    this.sdk = sdk;
  }

  @Override
  public void initialize(
      @NonNull String terminalId,
      @NonNull TerminalLanguage language,
      @NonNull PaymentCallback<Void> callback) {
    sdk.setDisplayLanguage(displayLanguageOf(language));
    sdk.connect(
        terminalId,
        new NovaPayFakeSdk.ConnectListener() {
          @Override
          public void onConnected() {
            callback.onSuccess(null);
          }

          @Override
          public void onConnectionFailed(@NonNull String reason) {
            callback.onError(
                new PosException(ErrorCode.TERMINAL_ERROR, "NovaPay connection failed: " + reason));
          }
        });
  }

  @Override
  public void pay(
      @NonNull PaymentRequest request,
      @NonNull PaymentEventSink events,
      @NonNull PaymentCallback<PaymentResult> callback) {
    String orderId = request.getOrderId();
    sdk.startTransaction(
        new NovaPayFakeSdk.TxnRequest(
            request.getAmountInCents(),
            typeOf(request),
            request.getInstallments(),
            orderId),
        new NovaPayFakeSdk.TransactionListener() {
          @Override
          public void onDisplayMessage(@NonNull String text) {
            events.emit(PaymentEvent.display(orderId, text));
          }

          @Override
          public void onCardDetected(@NonNull String entryMode) {
            events.emit(PaymentEvent.cardRead(orderId, entryModeText(entryMode)));
          }

          @Override
          public void onAuthorizing() {
            events.emit(PaymentEvent.processing(orderId));
          }

          @Override
          public void onApproved(@NonNull Receipt receipt) {
            PosLog.i(orderId, "NovaPay approved " + receipt.txnRef);
            callback.onSuccess(toApproved(receipt));
          }

          @Override
          public void onDeclined(@NonNull String reason, @NonNull String text) {
            PosLog.i(orderId, "NovaPay declined: " + reason);
            callback.onSuccess(toDeclined(reason, text));
          }

          @Override
          public void onError(@NonNull NovaError error, @NonNull String detail) {
            PosLog.w(orderId, "NovaPay error " + error + ": " + detail);
            callback.onSuccess(toResult(error, detail));
          }
        });
  }

  @Override
  public void cancel(
      @NonNull String transactionId, @NonNull PaymentCallback<CancellationResult> callback) {
    if (!transactionId.startsWith(TRANSACTION_PREFIX)) {
      callback.onSuccess(
          CancellationResult.rejected(ErrorCode.TRANSACTION_NOT_FOUND, "Not a NovaPay transaction"));
      return;
    }
    sdk.voidTransaction(
        transactionId.substring(TRANSACTION_PREFIX.length()),
        new NovaPayFakeSdk.VoidListener() {
          @Override
          public void onVoided() {
            callback.onSuccess(CancellationResult.cancelled("Transaction cancelled"));
          }

          @Override
          public void onVoidRefused(@NonNull String reason) {
            callback.onSuccess(toCancellation(reason));
          }
        });
  }

  @Override
  public void abort() {
    sdk.abortTransaction();
  }

  @Override
  public void dispose() {
    sdk.release();
  }

  /** The plugin's language in the SDK's own type. */
  static NovaPayFakeSdk.DisplayLanguage displayLanguageOf(TerminalLanguage language) {
    switch (language) {
      case EN:
        return NovaPayFakeSdk.DisplayLanguage.ENGLISH;
      case PT_BR:
      default:
        return NovaPayFakeSdk.DisplayLanguage.PORTUGUESE;
    }
  }

  private static TxnType typeOf(PaymentRequest request) {
    switch (request.getMethod()) {
      case CREDIT:
        return TxnType.CREDIT;
      case DEBIT:
        return TxnType.DEBIT;
      case VOUCHER:
        return TxnType.MEAL;
      case PIX:
      default:
        return TxnType.PIX;
    }
  }

  private static String entryModeText(String entryMode) {
    switch (entryMode) {
      case "CHIP":
        return "Chip";
      case "CONTACTLESS":
        return "Contactless";
      default:
        return entryMode;
    }
  }

  /** The PAN is masked here, before it leaves the adapter. */
  static PaymentResult toApproved(Receipt receipt) {
    return PaymentResult.approved(
        TRANSACTION_PREFIX + receipt.txnRef,
        receipt.authCode,
        receipt.scheme,
        PanMasker.mask(receipt.pan));
  }

  static PaymentResult toDeclined(String reason, String text) {
    return NovaPayFakeSdk.DECLINE_NO_FUNDS.equals(reason)
        ? PaymentResult.declined(ErrorCode.INSUFFICIENT_FUNDS, text)
        : PaymentResult.declined(ErrorCode.DECLINED, text);
  }

  static PaymentResult toResult(NovaError error, String detail) {
    switch (error) {
      case CANCELLED_BY_CARDHOLDER:
        return PaymentResult.cancelled("Cancelled by the customer");
      case TERMINAL_BUSY:
        return PaymentResult.failed(ErrorCode.GATEWAY_BUSY, detail);
      case NOT_CONNECTED:
        return PaymentResult.failed(ErrorCode.NOT_INITIALIZED, detail);
      case READER_FAILURE:
      default:
        return PaymentResult.failed(ErrorCode.TERMINAL_ERROR, "Terminal error: " + detail);
    }
  }

  static CancellationResult toCancellation(String reason) {
    switch (reason) {
      case NovaPayFakeSdk.VOID_UNKNOWN_TXN:
        return CancellationResult.rejected(
            ErrorCode.TRANSACTION_NOT_FOUND, "Transaction not found");
      case NovaPayFakeSdk.VOID_ALREADY_VOIDED:
        return CancellationResult.rejected(
            ErrorCode.ALREADY_CANCELLED, "Transaction already cancelled");
      default:
        return CancellationResult.rejected(ErrorCode.TERMINAL_ERROR, "Void refused: " + reason);
    }
  }
}
