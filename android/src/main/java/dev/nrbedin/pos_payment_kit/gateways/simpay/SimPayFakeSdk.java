package dev.nrbedin.pos_payment_kit.gateways.simpay;

import androidx.annotation.NonNull;
import androidx.annotation.Nullable;
import dev.nrbedin.pos_payment_kit.util.MagicAmountRules;
import java.util.HashMap;
import java.util.Map;
import java.util.concurrent.CountDownLatch;
import java.util.concurrent.TimeUnit;

/**
 * Simulated SDK of the fictional "SimPay" gateway, in the style of many terminal SDKs: every call
 * <b>blocks</b> until the terminal answers, and the result is a numeric response code.
 *
 * <p>Its types and codes are its own on purpose ({@link #RC_APPROVED}, product codes, its own
 * transaction id): {@link SimPayAdapter} turns them into the plugin's model. The outcome comes from
 * {@link MagicAmountRules}.
 *
 * <p>Calls must not run on the main thread.
 */
public final class SimPayFakeSdk {
  // Response codes.
  public static final int RC_APPROVED = 0;
  public static final int RC_INSUFFICIENT_FUNDS = 51;
  public static final int RC_CANCELLED_BY_USER = 17;
  public static final int RC_TERMINAL_FAILURE = 96;
  public static final int RC_NO_ANSWER = 91;
  public static final int RC_ABORTED = -1;
  public static final int RC_NOT_FOUND = 25;
  public static final int RC_ALREADY_VOIDED = 94;

  // Product codes.
  public static final int PRODUCT_CREDIT = 1;
  public static final int PRODUCT_DEBIT = 2;
  public static final int PRODUCT_VOUCHER = 3;
  public static final int PRODUCT_PIX = 4;

  /** Test card numbers returned by the simulated reader. The adapter must mask them. */
  static final String CREDIT_PAN = "4111111111111111";
  static final String DEBIT_PAN = "5555555555554444";
  static final String VOUCHER_PAN = "6062825624254001";

  /** Thrown by {@link #open} when the terminal cannot be opened. */
  public static final class SimPayException extends Exception {
    private final int responseCode;

    SimPayException(int responseCode, String message) {
      super(message);
      this.responseCode = responseCode;
    }

    public int getResponseCode() {
      return responseCode;
    }
  }

  /** Answer of {@link #sale}. Card fields are null for Pix and when not approved. */
  public static final class SaleResponse {
    public final int responseCode;
    @Nullable public final String nsu;
    @Nullable public final String authCode;
    @Nullable public final String brand;
    @Nullable public final String pan;
    @NonNull public final String displayText;

    SaleResponse(
        int responseCode,
        @Nullable String nsu,
        @Nullable String authCode,
        @Nullable String brand,
        @Nullable String pan,
        @NonNull String displayText) {
      this.responseCode = responseCode;
      this.nsu = nsu;
      this.authCode = authCode;
      this.brand = brand;
      this.pan = pan;
      this.displayText = displayText;
    }

    static SaleResponse error(int code, String text) {
      return new SaleResponse(code, null, null, null, null, text);
    }
  }

  /**
   * Waits between steps of the simulation. The real one sleeps and can be woken by {@link
   * #abort()}; tests use one that returns at once.
   */
  public interface Delay {
    /** Waits up to {@code ms}. Returns true if {@link #wake()} stopped the wait. */
    boolean await(long ms) throws InterruptedException;

    /** Stops the current or next wait. */
    void wake();

    /** Forgets an earlier {@link #wake()}, before a new call starts. */
    void reset();
  }

  /** {@link Delay} that really waits. */
  public static final class SleepingDelay implements Delay {
    private CountDownLatch latch = new CountDownLatch(1);

    @Override
    public boolean await(long ms) throws InterruptedException {
      CountDownLatch current;
      synchronized (this) {
        current = latch;
      }
      return current.await(ms, TimeUnit.MILLISECONDS);
    }

    @Override
    public synchronized void wake() {
      latch.countDown();
    }

    @Override
    public synchronized void reset() {
      latch = new CountDownLatch(1);
    }
  }

  static final long READ_CARD_MS = 1_500;
  static final long AUTHORIZE_MS = 1_500;
  /** How long the terminal "hangs" for a ,13 amount; longer than any sane timeout. */
  static final long HANG_MS = 5 * 60_000;

  private final Delay delay;
  private final Map<String, Boolean> voidedByNsu = new HashMap<>();
  @Nullable private String terminalId;
  private int nextNsu = 1;

  public SimPayFakeSdk(@NonNull Delay delay) {
    this.delay = delay;
  }

  /** Opens the terminal. Blocks. */
  public synchronized void open(@NonNull String terminalId) throws SimPayException {
    if (terminalId.trim().isEmpty()) {
      throw new SimPayException(RC_TERMINAL_FAILURE, "Invalid terminal id");
    }
    this.terminalId = terminalId;
  }

  /** Runs a sale. Blocks until the terminal answers or {@link #abort()} is called. */
  @NonNull
  public SaleResponse sale(long amountInCents, int product, int installments)
      throws InterruptedException {
    if (!isOpen()) {
      return SaleResponse.error(RC_TERMINAL_FAILURE, "Terminal is not open");
    }
    delay.reset();
    if (delay.await(READ_CARD_MS)) {
      return SaleResponse.error(RC_ABORTED, "Aborted");
    }
    switch (MagicAmountRules.outcomeFor(amountInCents)) {
      case INSUFFICIENT_FUNDS:
        return afterAuthorizing(SaleResponse.error(RC_INSUFFICIENT_FUNDS, "INSUFFICIENT FUNDS"));
      case TIMEOUT:
        return delay.await(HANG_MS)
            ? SaleResponse.error(RC_ABORTED, "Aborted")
            : SaleResponse.error(RC_NO_ANSWER, "NO ANSWER FROM HOST");
      case TERMINAL_ERROR:
        return SaleResponse.error(RC_TERMINAL_FAILURE, "READER FAILURE");
      case CANCELLED_BY_CUSTOMER:
        return SaleResponse.error(RC_CANCELLED_BY_USER, "CANCELLED BY USER");
      case APPROVED:
      default:
        return afterAuthorizing(approve(product));
    }
  }

  /** Voids an approved sale. Blocks. */
  public int voidSale(@NonNull String nsu) throws InterruptedException {
    delay.reset();
    if (delay.await(AUTHORIZE_MS)) {
      return RC_ABORTED;
    }
    synchronized (this) {
      Boolean voided = voidedByNsu.get(nsu);
      if (voided == null) {
        return RC_NOT_FOUND;
      }
      if (voided) {
        return RC_ALREADY_VOIDED;
      }
      voidedByNsu.put(nsu, true);
      return RC_APPROVED;
    }
  }

  /** Stops the call in progress, which then returns {@link #RC_ABORTED}. Any thread. */
  public void abort() {
    delay.wake();
  }

  /** Closes the terminal. */
  public synchronized void close() {
    terminalId = null;
    delay.wake();
  }

  private synchronized boolean isOpen() {
    return terminalId != null;
  }

  private SaleResponse afterAuthorizing(SaleResponse response) throws InterruptedException {
    return delay.await(AUTHORIZE_MS) ? SaleResponse.error(RC_ABORTED, "Aborted") : response;
  }

  private synchronized SaleResponse approve(int product) {
    String nsu = String.format("%06d", nextNsu++);
    voidedByNsu.put(nsu, false);
    String authCode = String.format("%06d", (Integer.parseInt(nsu) * 7919) % 1_000_000);
    switch (product) {
      case PRODUCT_CREDIT:
        return new SaleResponse(RC_APPROVED, nsu, authCode, "Visa", CREDIT_PAN, "APPROVED");
      case PRODUCT_DEBIT:
        return new SaleResponse(RC_APPROVED, nsu, authCode, "Mastercard", DEBIT_PAN, "APPROVED");
      case PRODUCT_VOUCHER:
        return new SaleResponse(
            RC_APPROVED, nsu, authCode, "Meal Voucher", VOUCHER_PAN, "APPROVED");
      default:
        return new SaleResponse(RC_APPROVED, nsu, authCode, null, null, "PIX RECEIVED");
    }
  }
}
