package dev.nrbedin.pos_payment_kit.gateways.novapay;

import androidx.annotation.NonNull;
import androidx.annotation.Nullable;
import dev.nrbedin.pos_payment_kit.util.MagicAmountRules;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.concurrent.Executors;
import java.util.concurrent.ScheduledExecutorService;
import java.util.concurrent.ScheduledFuture;
import java.util.concurrent.TimeUnit;

/**
 * Simulated SDK of the fictional "NovaPay" gateway, in the style of listener-based terminal SDKs:
 * calls return at once, and the SDK reports each step later through a listener, from its own
 * thread. During a payment it sends the texts the terminal shows to the customer.
 *
 * <p>Its types are its own on purpose ({@link TxnType}, {@link NovaError}, decline reason codes,
 * receipts): {@link NovaPayAdapter} turns them into the plugin's model. The outcome comes from
 * {@link MagicAmountRules}.
 */
public final class NovaPayFakeSdk {
  /** Transaction types of the NovaPay SDK. */
  public enum TxnType {
    CREDIT,
    DEBIT,
    MEAL,
    PIX
  }

  /** Errors reported by {@link TransactionListener#onError}. */
  public enum NovaError {
    NOT_CONNECTED,
    TERMINAL_BUSY,
    READER_FAILURE,
    CANCELLED_BY_CARDHOLDER
  }

  /** Decline reason for insufficient funds. Any other reason is a generic decline. */
  public static final String DECLINE_NO_FUNDS = "NF";

  /** Reasons sent to {@link VoidListener#onVoidRefused}. */
  public static final String VOID_UNKNOWN_TXN = "UNKNOWN_TXN";

  public static final String VOID_ALREADY_VOIDED = "ALREADY_VOIDED";

  /** Languages of the terminal display. Portuguese by default, like a Brazilian POS. */
  public enum DisplayLanguage {
    PORTUGUESE(
        new Texts(
            "Insira ou aproxime o cartão",
            "Digite a senha",
            "Processando...",
            "Retire o cartão",
            "Leia o QR Code no terminal")),
    ENGLISH(
        new Texts(
            "Insert or tap the card",
            "Enter the PIN",
            "Processing...",
            "Remove the card",
            "Scan the QR code on the terminal"));

    /** Texts the terminal shows in this language. */
    public final Texts texts;

    DisplayLanguage(Texts texts) {
      this.texts = texts;
    }
  }

  /** Texts the terminal shows to the customer during a payment. */
  public static final class Texts {
    public final String insertCard;
    public final String enterPin;
    public final String processing;
    public final String removeCard;
    public final String scanQr;

    Texts(
        String insertCard, String enterPin, String processing, String removeCard, String scanQr) {
      this.insertCard = insertCard;
      this.enterPin = enterPin;
      this.processing = processing;
      this.removeCard = removeCard;
      this.scanQr = scanQr;
    }
  }

  /** Test card number returned by the simulated reader. The adapter must mask it. */
  static final String TEST_PAN = "5105105105105100";

  // Timeline of a card payment, in ms from the start.
  static final long CARD_READ_AT = 2_000;
  static final long PIN_DONE_AT = 3_500;
  static final long AUTHORIZED_AT = 5_000;
  static final long REMOVE_CARD_AT = 5_000;
  static final long RESULT_AT = 5_800;
  static final long CONNECT_MS = 500;
  static final long VOID_MS = 1_500;

  /** Receipt of an approved payment. Card fields are null for Pix. */
  public static final class Receipt {
    @NonNull public final String txnRef;
    @NonNull public final String authCode;
    @Nullable public final String scheme;
    @Nullable public final String pan;

    Receipt(
        @NonNull String txnRef,
        @NonNull String authCode,
        @Nullable String scheme,
        @Nullable String pan) {
      this.txnRef = txnRef;
      this.authCode = authCode;
      this.scheme = scheme;
      this.pan = pan;
    }
  }

  /** Request of {@link #startTransaction}. */
  public static final class TxnRequest {
    final long amountInCents;
    final TxnType type;
    final int installments;
    final String reference;

    public TxnRequest(long amountInCents, TxnType type, int installments, String reference) {
      this.amountInCents = amountInCents;
      this.type = type;
      this.installments = installments;
      this.reference = reference;
    }
  }

  public interface ConnectListener {
    void onConnected();

    void onConnectionFailed(@NonNull String reason);
  }

  /** Steps of a payment. Called on the SDK thread. After a final call, nothing else comes. */
  public interface TransactionListener {
    void onDisplayMessage(@NonNull String text);

    void onCardDetected(@NonNull String entryMode);

    void onAuthorizing();

    void onApproved(@NonNull Receipt receipt);

    void onDeclined(@NonNull String reason, @NonNull String text);

    void onError(@NonNull NovaError error, @NonNull String detail);
  }

  public interface VoidListener {
    void onVoided();

    void onVoidRefused(@NonNull String reason);
  }

  /** Runs the SDK's delayed steps. The real one is a background thread; tests use a fake clock. */
  public interface Scheduler {
    interface Handle {
      void cancel();
    }

    @NonNull
    Handle schedule(@NonNull Runnable task, long delayMs);

    void shutdown();
  }

  /** {@link Scheduler} on a single background thread named "NovaPay". */
  @NonNull
  public static Scheduler backgroundScheduler() {
    ScheduledExecutorService executor =
        Executors.newSingleThreadScheduledExecutor(runnable -> new Thread(runnable, "NovaPay"));
    return new Scheduler() {
      @NonNull
      @Override
      public Handle schedule(@NonNull Runnable task, long delayMs) {
        ScheduledFuture<?> future = executor.schedule(task, delayMs, TimeUnit.MILLISECONDS);
        return () -> future.cancel(false);
      }

      @Override
      public void shutdown() {
        executor.shutdownNow();
      }
    };
  }

  private final Scheduler scheduler;
  private final Map<String, Boolean> voidedByRef = new HashMap<>();
  private final List<Scheduler.Handle> pending = new ArrayList<>();
  private DisplayLanguage displayLanguage = DisplayLanguage.PORTUGUESE;
  private boolean connected;
  private boolean released;
  /** Changes on every transaction, so steps of an aborted one are ignored. */
  private int transactionToken;
  private boolean inTransaction;
  private int nextRef = 1;

  public NovaPayFakeSdk(@NonNull Scheduler scheduler) {
    this.scheduler = scheduler;
  }

  /** Language of the next texts on the display. */
  public synchronized void setDisplayLanguage(@NonNull DisplayLanguage language) {
    displayLanguage = language;
  }

  /** Connects to the terminal. Answers later on the listener. */
  public synchronized void connect(@NonNull String terminalId, @NonNull ConnectListener listener) {
    if (released) {
      throw new IllegalStateException("NovaPay SDK was released");
    }
    scheduler.schedule(
        () -> {
          if (terminalId.trim().isEmpty()) {
            listener.onConnectionFailed("INVALID_TERMINAL");
            return;
          }
          synchronized (this) {
            connected = true;
          }
          listener.onConnected();
        },
        CONNECT_MS);
  }

  /** Starts a payment. Every step comes later on {@code listener}. */
  public synchronized void startTransaction(
      @NonNull TxnRequest request, @NonNull TransactionListener listener) {
    if (!connected) {
      later(0, () -> listener.onError(NovaError.NOT_CONNECTED, "Call connect first"), -1);
      return;
    }
    if (inTransaction) {
      later(0, () -> listener.onError(NovaError.TERMINAL_BUSY, "Transaction in progress"), -1);
      return;
    }
    inTransaction = true;
    int token = ++transactionToken;
    if (request.type == TxnType.PIX) {
      schedulePix(request, listener, token);
    } else {
      scheduleCard(request, listener, token);
    }
  }

  /** Stops the payment in progress. The listener gets no more calls. */
  public synchronized void abortTransaction() {
    transactionToken++;
    inTransaction = false;
    for (Scheduler.Handle handle : pending) {
      handle.cancel();
    }
    pending.clear();
  }

  /** Voids an approved payment. Answers later on the listener. */
  public synchronized void voidTransaction(@NonNull String txnRef, @NonNull VoidListener listener) {
    later(
        VOID_MS,
        () -> {
          String refusal;
          synchronized (this) {
            Boolean voided = voidedByRef.get(txnRef);
            if (voided == null) {
              refusal = VOID_UNKNOWN_TXN;
            } else if (voided) {
              refusal = VOID_ALREADY_VOIDED;
            } else {
              voidedByRef.put(txnRef, true);
              refusal = null;
            }
          }
          if (refusal == null) {
            listener.onVoided();
          } else {
            listener.onVoidRefused(refusal);
          }
        },
        -1);
  }

  /** Disconnects and stops the SDK thread. The SDK cannot be used after this. */
  public synchronized void release() {
    abortTransaction();
    connected = false;
    released = true;
    scheduler.shutdown();
  }

  private void scheduleCard(TxnRequest request, TransactionListener listener, int token) {
    Texts texts = displayLanguage.texts;
    later(0, () -> listener.onDisplayMessage(texts.insertCard), token);
    MagicAmountRules.Outcome outcome = MagicAmountRules.outcomeFor(request.amountInCents);
    if (outcome == MagicAmountRules.Outcome.TERMINAL_ERROR) {
      finishAt(CARD_READ_AT, token, () -> listener.onError(NovaError.READER_FAILURE, "Chip error"));
      return;
    }
    later(CARD_READ_AT, () -> listener.onCardDetected("CHIP"), token);
    later(CARD_READ_AT, () -> listener.onDisplayMessage(texts.enterPin), token);
    if (outcome == MagicAmountRules.Outcome.CANCELLED_BY_CUSTOMER) {
      finishAt(
          PIN_DONE_AT,
          token,
          () -> listener.onError(NovaError.CANCELLED_BY_CARDHOLDER, "Cancel key pressed"));
      return;
    }
    later(PIN_DONE_AT, () -> listener.onDisplayMessage(texts.processing), token);
    later(PIN_DONE_AT, listener::onAuthorizing, token);
    if (outcome == MagicAmountRules.Outcome.TIMEOUT) {
      return; // The host never answers; the transaction stays open until aborted.
    }
    later(REMOVE_CARD_AT, () -> listener.onDisplayMessage(texts.removeCard), token);
    if (outcome == MagicAmountRules.Outcome.INSUFFICIENT_FUNDS) {
      finishAt(
          RESULT_AT, token, () -> listener.onDeclined(DECLINE_NO_FUNDS, "Insufficient funds"));
    } else {
      finishAt(RESULT_AT, token, () -> listener.onApproved(approve(request.type)));
    }
  }

  private void schedulePix(TxnRequest request, TransactionListener listener, int token) {
    later(0, () -> listener.onDisplayMessage(displayLanguage.texts.scanQr), token);
    MagicAmountRules.Outcome outcome = MagicAmountRules.outcomeFor(request.amountInCents);
    switch (outcome) {
      case TERMINAL_ERROR:
        finishAt(CARD_READ_AT, token, () -> listener.onError(NovaError.READER_FAILURE, "QR error"));
        return;
      case CANCELLED_BY_CUSTOMER:
        finishAt(
            CARD_READ_AT,
            token,
            () -> listener.onError(NovaError.CANCELLED_BY_CARDHOLDER, "Cancel key pressed"));
        return;
      default:
        break;
    }
    later(CARD_READ_AT, listener::onAuthorizing, token);
    if (outcome == MagicAmountRules.Outcome.TIMEOUT) {
      return;
    }
    if (outcome == MagicAmountRules.Outcome.INSUFFICIENT_FUNDS) {
      finishAt(
          AUTHORIZED_AT, token, () -> listener.onDeclined(DECLINE_NO_FUNDS, "Insufficient funds"));
    } else {
      finishAt(AUTHORIZED_AT, token, () -> listener.onApproved(approve(request.type)));
    }
  }

  /** Schedules the final step: it also ends the transaction. */
  private void finishAt(long delayMs, int token, Runnable step) {
    later(
        delayMs,
        () -> {
          synchronized (this) {
            inTransaction = false;
            pending.clear();
          }
          step.run();
        },
        token);
  }

  /**
   * Schedules a step. With a token (>= 0), the step is skipped if the transaction was aborted in
   * the meantime.
   */
  private synchronized void later(long delayMs, Runnable step, int token) {
    Scheduler.Handle handle =
        scheduler.schedule(
            () -> {
              synchronized (this) {
                if (token >= 0 && token != transactionToken) {
                  return;
                }
              }
              step.run();
            },
            delayMs);
    if (token >= 0) {
      pending.add(handle);
    }
  }

  private synchronized Receipt approve(TxnType type) {
    String ref = String.format("%08d", nextRef++);
    voidedByRef.put(ref, false);
    String authCode = "N" + String.format("%05d", (Integer.parseInt(ref) * 104_729) % 100_000);
    switch (type) {
      case CREDIT:
        return new Receipt(ref, authCode, "Elo", TEST_PAN);
      case DEBIT:
        return new Receipt(ref, authCode, "Maestro", TEST_PAN);
      case MEAL:
        return new Receipt(ref, authCode, "Meal Voucher", TEST_PAN);
      case PIX:
      default:
        return new Receipt(ref, authCode, null, null);
    }
  }
}
