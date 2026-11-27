package dev.nrbedin.pos_payment_kit.gateways.novapay;

import static org.junit.Assert.assertEquals;
import static org.junit.Assert.assertNull;
import static org.junit.Assert.assertTrue;

import androidx.annotation.NonNull;
import dev.nrbedin.pos_payment_kit.core.TerminalLanguage;
import dev.nrbedin.pos_payment_kit.core.CancellationResult;
import dev.nrbedin.pos_payment_kit.core.ErrorCode;
import dev.nrbedin.pos_payment_kit.core.GatewayFactory;
import dev.nrbedin.pos_payment_kit.core.GatewayType;
import dev.nrbedin.pos_payment_kit.core.PaymentEvent;
import dev.nrbedin.pos_payment_kit.core.PaymentMethod;
import dev.nrbedin.pos_payment_kit.core.PaymentRequest;
import dev.nrbedin.pos_payment_kit.core.PaymentResult;
import dev.nrbedin.pos_payment_kit.core.PosException;
import dev.nrbedin.pos_payment_kit.core.TerminalSession;
import dev.nrbedin.pos_payment_kit.support.FakeScheduler;
import dev.nrbedin.pos_payment_kit.support.Recorder;
import java.util.ArrayList;
import java.util.EnumMap;
import java.util.List;
import java.util.Map;
import org.junit.Before;
import org.junit.Test;

public class NovaPayAdapterTest {
  private static final NovaPayFakeSdk.Texts PT = NovaPayFakeSdk.DisplayLanguage.PORTUGUESE.texts;
  private static final NovaPayFakeSdk.Texts EN = NovaPayFakeSdk.DisplayLanguage.ENGLISH.texts;

  /** NovaPay scheduler on the test's manual clock. */
  private static final class ClockScheduler implements NovaPayFakeSdk.Scheduler {
    final FakeScheduler clock;
    boolean shutdown;

    ClockScheduler(FakeScheduler clock) {
      this.clock = clock;
    }

    @NonNull
    @Override
    public Handle schedule(@NonNull Runnable task, long delayMs) {
      return clock.postDelayed(task, delayMs)::cancel;
    }

    @Override
    public void shutdown() {
      shutdown = true;
    }
  }

  private FakeScheduler clock;
  private ClockScheduler sdkScheduler;
  private NovaPayAdapter adapter;
  private final List<PaymentEvent> events = new ArrayList<>();

  @Before
  public void setUp() {
    clock = new FakeScheduler();
    sdkScheduler = new ClockScheduler(clock);
    adapter = new NovaPayAdapter(new NovaPayFakeSdk(sdkScheduler));
    Recorder<Void> connected = new Recorder<>();
    adapter.initialize("T-01", TerminalLanguage.PT_BR, connected);
    clock.advanceBy(NovaPayFakeSdk.CONNECT_MS);
    assertEquals(1, connected.values.size());
  }

  private Recorder<PaymentResult> startPayment(long cents, PaymentMethod method)
      throws PosException {
    Recorder<PaymentResult> result = new Recorder<>();
    adapter.pay(new PaymentRequest(cents, method, 1, "order-1"), events::add, result);
    return result;
  }

  private PaymentResult pay(long cents, PaymentMethod method) throws PosException {
    Recorder<PaymentResult> result = startPayment(cents, method);
    clock.advanceBy(10_000);
    return result.single();
  }

  private CancellationResult cancel(String transactionId) {
    Recorder<CancellationResult> result = new Recorder<>();
    adapter.cancel(transactionId, result);
    clock.advanceBy(NovaPayFakeSdk.VOID_MS);
    return result.single();
  }

  private List<String> describeEvents() {
    List<String> out = new ArrayList<>();
    for (PaymentEvent event : events) {
      out.add(
          event.getType().getWireName() + (event.getMessage() == null ? "" : ":" + event.getMessage()));
    }
    return out;
  }

  @Test
  public void initialize_withABlankTerminalId_reportsTerminalError() {
    NovaPayAdapter other = new NovaPayAdapter(new NovaPayFakeSdk(new ClockScheduler(clock)));
    Recorder<Void> connected = new Recorder<>();

    other.initialize(" ", TerminalLanguage.PT_BR, connected);
    clock.advanceBy(NovaPayFakeSdk.CONNECT_MS);

    assertEquals(ErrorCode.TERMINAL_ERROR, connected.errors.get(0).getCode());
  }

  @Test
  public void pay_card_sendsTheTerminalMessagesInOrder() throws PosException {
    PaymentResult result = pay(2590, PaymentMethod.CREDIT);

    assertEquals(
        List.of(
            "display:" + PT.insertCard,
            "cardRead:Chip",
            "display:" + PT.enterPin,
            "display:" + PT.processing,
            "processing",
            "display:" + PT.removeCard),
        describeEvents());
    assertEquals(PaymentResult.Status.APPROVED, result.getStatus());
  }

  @Test
  public void pay_inEnglish_showsTheEnglishTexts() throws PosException {
    Recorder<Void> connected = new Recorder<>();
    adapter.initialize("T-01", TerminalLanguage.EN, connected);
    clock.advanceBy(NovaPayFakeSdk.CONNECT_MS);

    pay(2590, PaymentMethod.CREDIT);

    assertEquals(
        List.of(
            "display:" + EN.insertCard,
            "cardRead:Chip",
            "display:" + EN.enterPin,
            "display:" + EN.processing,
            "processing",
            "display:" + EN.removeCard),
        describeEvents());
  }

  @Test
  public void displayLanguageOf_mapsEveryLanguage() {
    assertEquals(
        NovaPayFakeSdk.DisplayLanguage.PORTUGUESE,
        NovaPayAdapter.displayLanguageOf(TerminalLanguage.PT_BR));
    assertEquals(
        NovaPayFakeSdk.DisplayLanguage.ENGLISH,
        NovaPayAdapter.displayLanguageOf(TerminalLanguage.EN));
  }

  @Test
  public void pay_isAsynchronousAndFollowsTheTimeline() throws PosException {
    Recorder<PaymentResult> result = startPayment(1000, PaymentMethod.DEBIT);
    assertTrue(events.isEmpty()); // Nothing happens on the calling thread.

    clock.advanceBy(0);
    assertEquals(1, events.size());

    clock.advanceBy(NovaPayFakeSdk.CARD_READ_AT - 1);
    assertEquals(1, events.size());

    clock.advanceBy(1);
    assertEquals(3, events.size());

    clock.advanceBy(NovaPayFakeSdk.RESULT_AT);
    assertEquals(1, result.calls());
  }

  @Test
  public void pay_approved_masksThePanAndPrefixesTheTransactionId() throws PosException {
    PaymentResult result = pay(1000, PaymentMethod.CREDIT);

    assertTrue(result.getTransactionId().startsWith(NovaPayAdapter.TRANSACTION_PREFIX));
    assertEquals("Elo", result.getCardBrand());
    assertEquals("**** **** **** 5100", result.getMaskedPan());
  }

  @Test
  public void pay_mapsTheMagicAmounts() throws PosException {
    PaymentResult declined = pay(1005, PaymentMethod.DEBIT);
    assertEquals(PaymentResult.Status.DECLINED, declined.getStatus());
    assertEquals(ErrorCode.INSUFFICIENT_FUNDS, declined.getErrorCode());

    PaymentResult failed = pay(1066, PaymentMethod.DEBIT);
    assertEquals(PaymentResult.Status.FAILED, failed.getStatus());
    assertEquals(ErrorCode.TERMINAL_ERROR, failed.getErrorCode());

    assertEquals(PaymentResult.Status.CANCELLED, pay(1077, PaymentMethod.DEBIT).getStatus());
  }

  @Test
  public void pay_timeoutAmount_neverAnswers() throws PosException {
    Recorder<PaymentResult> result = startPayment(1013, PaymentMethod.CREDIT);

    clock.advanceBy(10 * 60_000);

    assertEquals(0, result.calls());
    assertEquals(PaymentEvent.Type.PROCESSING, events.get(events.size() - 1).getType());
  }

  @Test
  public void pay_pix_showsTheQrMessageAndHasNoCardData() throws PosException {
    PaymentResult result = pay(1000, PaymentMethod.PIX);

    assertEquals(
        List.of("display:" + PT.scanQr, "processing"), describeEvents());
    assertEquals(PaymentResult.Status.APPROVED, result.getStatus());
    assertNull(result.getCardBrand());
    assertNull(result.getMaskedPan());
  }

  @Test
  public void pay_whileTheSdkIsBusy_failsWithGatewayBusy() throws PosException {
    startPayment(1000, PaymentMethod.CREDIT);
    Recorder<PaymentResult> second = startPayment(2000, PaymentMethod.CREDIT);

    clock.advanceBy(0);

    assertEquals(ErrorCode.GATEWAY_BUSY, second.single().getErrorCode());
  }

  @Test
  public void abort_stopsTheMessagesAndTheResult() throws PosException {
    Recorder<PaymentResult> result = startPayment(1000, PaymentMethod.CREDIT);
    clock.advanceBy(NovaPayFakeSdk.CARD_READ_AT);
    int before = events.size();

    adapter.abort();
    clock.advanceBy(10_000);

    assertEquals(before, events.size());
    assertEquals(0, result.calls());
    assertEquals(PaymentResult.Status.APPROVED, pay(1000, PaymentMethod.CREDIT).getStatus());
  }

  @Test
  public void cancel_voidsAnApprovedPaymentOnce() throws PosException {
    String transactionId = pay(1000, PaymentMethod.CREDIT).getTransactionId();

    assertTrue(cancel(transactionId).isCancelled());
    assertEquals(ErrorCode.ALREADY_CANCELLED, cancel(transactionId).getErrorCode());
  }

  @Test
  public void cancel_unknownOrForeignTransactions_areNotFound() {
    assertEquals(ErrorCode.TRANSACTION_NOT_FOUND, cancel("NP-99999999").getErrorCode());

    Recorder<CancellationResult> foreign = new Recorder<>();
    adapter.cancel("SP-000001", foreign);
    assertEquals(ErrorCode.TRANSACTION_NOT_FOUND, foreign.single().getErrorCode());
  }

  @Test
  public void dispose_releasesTheSdkThread() {
    adapter.dispose();

    assertTrue(sdkScheduler.shutdown);
  }

  @Test
  public void withTheSession_aTimeoutAbortsTheSdkAndFreesTheTerminal() throws PosException {
    Map<GatewayType, GatewayFactory.Provider> providers = new EnumMap<>(GatewayType.class);
    providers.put(GatewayType.NOVA_PAY, () -> adapter);
    TerminalSession session = new TerminalSession(new GatewayFactory(providers), clock, events::add);
    Recorder<Void> ready = new Recorder<>();
    session.initialize(GatewayType.NOVA_PAY, "T-01", 8_000, TerminalLanguage.PT_BR, ready);
    clock.advanceBy(NovaPayFakeSdk.CONNECT_MS);
    assertEquals(1, ready.values.size());

    Recorder<PaymentResult> timedOut = new Recorder<>();
    session.pay(new PaymentRequest(1013, PaymentMethod.CREDIT, 1, "order-1"), timedOut);
    clock.advanceBy(8_000);
    assertEquals(PaymentResult.Status.TIMED_OUT, timedOut.single().getStatus());
    assertEquals(PaymentEvent.Type.FINISHED, events.get(events.size() - 1).getType());

    events.clear();
    Recorder<PaymentResult> next = new Recorder<>();
    session.pay(new PaymentRequest(1000, PaymentMethod.CREDIT, 1, "order-2"), next);
    clock.advanceBy(10_000);
    assertEquals(PaymentResult.Status.APPROVED, next.single().getStatus());
    assertEquals(PaymentEvent.Type.DISPLAY, events.get(0).getType());
    assertEquals(PaymentEvent.Type.FINISHED, events.get(events.size() - 1).getType());
  }
}
