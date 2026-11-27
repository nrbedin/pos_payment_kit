package dev.nrbedin.pos_payment_kit.core;

import static org.junit.Assert.assertEquals;
import static org.junit.Assert.assertNull;
import static org.junit.Assert.assertThrows;
import static org.junit.Assert.assertTrue;

import dev.nrbedin.pos_payment_kit.support.FakeAdapter;
import dev.nrbedin.pos_payment_kit.support.FakeScheduler;
import dev.nrbedin.pos_payment_kit.support.Recorder;
import java.util.ArrayList;
import java.util.EnumMap;
import java.util.List;
import java.util.Map;
import org.junit.Before;
import org.junit.Test;

public class TerminalSessionTest {
  private static final long TIMEOUT_MS = 5_000;

  private final List<FakeAdapter> created = new ArrayList<>();
  private final List<PaymentEvent> events = new ArrayList<>();
  private FakeScheduler scheduler;
  private TerminalSession session;

  @Before
  public void setUp() {
    scheduler = new FakeScheduler();
    Map<GatewayType, GatewayFactory.Provider> providers = new EnumMap<>(GatewayType.class);
    providers.put(
        GatewayType.SIM_PAY,
        () -> {
          FakeAdapter adapter = new FakeAdapter();
          created.add(adapter);
          return adapter;
        });
    session = new TerminalSession(new GatewayFactory(providers), scheduler, events::add);
  }

  private FakeAdapter initialize() throws PosException {
    Recorder<Void> done = new Recorder<>();
    session.initialize(GatewayType.SIM_PAY, "T-01", TIMEOUT_MS, TerminalLanguage.PT_BR, done);
    assertEquals(1, done.values.size());
    return created.get(created.size() - 1);
  }

  private static PaymentRequest request() throws PosException {
    return new PaymentRequest(1000, PaymentMethod.DEBIT, 1, "order-1");
  }

  private static PaymentResult approved() {
    return PaymentResult.approved("tx-1", "A1", "Visa", "**** **** **** 1234");
  }

  // --- initialize --------------------------------------------------------------------------

  @Test
  public void initialize_opensTheAdapterAndReportsStatus() throws PosException {
    FakeAdapter adapter = initialize();

    assertEquals("T-01", adapter.terminalId);
    Map<String, Object> status = session.getStatus();
    assertEquals(true, status.get("initialized"));
    assertEquals("simPay", status.get("gateway"));
    assertEquals(false, status.get("busy"));
  }

  @Test
  public void initialize_passesTheLanguageToTheAdapter() throws PosException {
    session.initialize(GatewayType.SIM_PAY, "T-01", TIMEOUT_MS, TerminalLanguage.EN, new Recorder<>());

    assertEquals(TerminalLanguage.EN, created.get(0).language);
  }

  @Test
  public void initialize_withAGatewayThatIsNotAvailable_throwsUnknownGateway() {
    PosException error =
        assertThrows(
            PosException.class,
            () -> session.initialize(GatewayType.NOVA_PAY, "T-01", TIMEOUT_MS, TerminalLanguage.PT_BR, new Recorder<>()));
    assertEquals(ErrorCode.UNKNOWN_GATEWAY, error.getCode());
  }

  @Test
  public void initialize_whenTheSdkFails_reportsTheErrorAndStaysNotInitialized()
      throws PosException {
    Map<GatewayType, GatewayFactory.Provider> providers = new EnumMap<>(GatewayType.class);
    FakeAdapter failing = new FakeAdapter();
    failing.initializeError = new PosException(ErrorCode.TERMINAL_ERROR, "No terminal");
    providers.put(GatewayType.SIM_PAY, () -> failing);
    session = new TerminalSession(new GatewayFactory(providers), scheduler, events::add);
    Recorder<Void> done = new Recorder<>();

    session.initialize(GatewayType.SIM_PAY, "T-01", TIMEOUT_MS, TerminalLanguage.PT_BR, done);

    assertEquals(ErrorCode.TERMINAL_ERROR, done.errors.get(0).getCode());
    assertEquals(1, failing.disposeCount);
    assertEquals(false, session.getStatus().get("initialized"));
  }

  @Test
  public void initialize_again_disposesThePreviousAdapter() throws PosException {
    FakeAdapter first = initialize();
    FakeAdapter second = initialize();

    assertEquals(1, first.disposeCount);
    assertEquals(0, second.disposeCount);
  }

  @Test
  public void initialize_whileAnotherInitializeRuns_throwsBusy() throws PosException {
    Map<GatewayType, GatewayFactory.Provider> providers = new EnumMap<>(GatewayType.class);
    FakeAdapter slow = new FakeAdapter();
    slow.answerInitializeAtOnce = false;
    providers.put(GatewayType.SIM_PAY, () -> slow);
    session = new TerminalSession(new GatewayFactory(providers), scheduler, events::add);
    session.initialize(GatewayType.SIM_PAY, "T-01", TIMEOUT_MS, TerminalLanguage.PT_BR, new Recorder<>());

    PosException error =
        assertThrows(
            PosException.class,
            () -> session.initialize(GatewayType.SIM_PAY, "T-02", TIMEOUT_MS, TerminalLanguage.PT_BR, new Recorder<>()));
    assertEquals(ErrorCode.GATEWAY_BUSY, error.getCode());
    assertEquals(true, session.getStatus().get("busy"));
  }

  // --- pay ---------------------------------------------------------------------------------

  @Test
  public void pay_beforeInitialize_throwsNotInitialized() {
    PosException error =
        assertThrows(PosException.class, () -> session.pay(request(), new Recorder<>()));
    assertEquals(ErrorCode.NOT_INITIALIZED, error.getCode());
  }

  @Test
  public void pay_forwardsEventsAndTheResult_thenSendsFinished() throws PosException {
    FakeAdapter adapter = initialize();
    Recorder<PaymentResult> result = new Recorder<>();

    session.pay(request(), result);
    adapter.events.emit(PaymentEvent.display("order-1", "Insert or tap the card"));
    adapter.payCallback.onSuccess(approved());

    assertEquals(PaymentResult.Status.APPROVED, result.single().getStatus());
    assertEquals(2, events.size());
    assertEquals(PaymentEvent.Type.DISPLAY, events.get(0).getType());
    assertEquals(PaymentEvent.Type.FINISHED, events.get(1).getType());
    assertEquals("order-1", events.get(1).getOrderId());
    assertEquals(0, scheduler.pendingTasks()); // The timeout was cancelled.
  }

  @Test
  public void pay_whileAnotherPaymentRuns_throwsBusy() throws PosException {
    initialize();
    session.pay(request(), new Recorder<>());

    PosException error =
        assertThrows(PosException.class, () -> session.pay(request(), new Recorder<>()));
    assertEquals(ErrorCode.GATEWAY_BUSY, error.getCode());
    assertEquals(true, session.getStatus().get("busy"));
  }

  @Test
  public void pay_whenTheTerminalDoesNotAnswer_timesOutAndAbortsTheAdapter()
      throws PosException {
    FakeAdapter adapter = initialize();
    Recorder<PaymentResult> result = new Recorder<>();
    session.pay(request(), result);

    scheduler.advanceBy(TIMEOUT_MS - 1);
    assertEquals(0, result.calls());

    scheduler.advanceBy(1);
    assertEquals(PaymentResult.Status.TIMED_OUT, result.single().getStatus());
    assertEquals(ErrorCode.TIMEOUT, result.single().getErrorCode());
    assertEquals(1, adapter.abortCount);
    assertEquals(false, session.getStatus().get("busy"));
  }

  @Test
  public void pay_dropsAnswersAndEventsThatArriveAfterTheTimeout() throws PosException {
    FakeAdapter adapter = initialize();
    Recorder<PaymentResult> result = new Recorder<>();
    session.pay(request(), result);
    scheduler.advanceBy(TIMEOUT_MS);
    events.clear();

    adapter.events.emit(PaymentEvent.display("order-1", "Late message"));
    adapter.payCallback.onSuccess(approved());

    assertEquals(1, result.calls());
    assertTrue(events.isEmpty());
  }

  @Test
  public void pay_whenTheAdapterReportsAnError_failsWithItsCode() throws PosException {
    FakeAdapter adapter = initialize();
    Recorder<PaymentResult> result = new Recorder<>();
    session.pay(request(), result);

    adapter.payCallback.onError(new PosException(ErrorCode.TERMINAL_ERROR, "Reader failed"));

    PaymentResult value = result.single();
    assertEquals(PaymentResult.Status.FAILED, value.getStatus());
    assertEquals(ErrorCode.TERMINAL_ERROR, value.getErrorCode());
    assertEquals("Reader failed", value.getMessage());
    assertEquals(0, adapter.abortCount);
  }

  @Test
  public void pay_whenTheAdapterThrows_failsWithTerminalError() throws PosException {
    FakeAdapter adapter = initialize();
    adapter.payThrows = new IllegalStateException("boom");
    Recorder<PaymentResult> result = new Recorder<>();

    session.pay(request(), result);

    assertEquals(ErrorCode.TERMINAL_ERROR, result.single().getErrorCode());
    assertEquals(false, session.getStatus().get("busy"));
  }

  // --- cancel ------------------------------------------------------------------------------

  @Test
  public void cancel_returnsTheAdapterResultWithoutAFinishedEvent() throws PosException {
    FakeAdapter adapter = initialize();
    Recorder<CancellationResult> result = new Recorder<>();

    session.cancel("tx-1", result);
    adapter.cancelCallback.onSuccess(CancellationResult.cancelled("Cancelled"));

    assertEquals("tx-1", adapter.lastTransactionId);
    assertTrue(result.single().isCancelled());
    assertTrue(events.isEmpty());
  }

  @Test
  public void cancel_whenTheTerminalDoesNotAnswer_isRejectedWithTimeout() throws PosException {
    initialize();
    Recorder<CancellationResult> result = new Recorder<>();
    session.cancel("tx-1", result);

    scheduler.advanceBy(TIMEOUT_MS);

    assertEquals(ErrorCode.TIMEOUT, result.single().getErrorCode());
  }

  @Test
  public void cancel_whilePaying_throwsBusy() throws PosException {
    initialize();
    session.pay(request(), new Recorder<>());

    PosException error =
        assertThrows(PosException.class, () -> session.cancel("tx-1", new Recorder<>()));
    assertEquals(ErrorCode.GATEWAY_BUSY, error.getCode());
  }

  // --- dispose -----------------------------------------------------------------------------

  @Test
  public void dispose_duringAPayment_endsItAndReleasesTheAdapter() throws PosException {
    FakeAdapter adapter = initialize();
    Recorder<PaymentResult> result = new Recorder<>();
    session.pay(request(), result);

    session.dispose();

    assertEquals(PaymentResult.Status.FAILED, result.single().getStatus());
    assertEquals(1, adapter.abortCount);
    assertEquals(1, adapter.disposeCount);
    assertEquals(false, session.getStatus().get("initialized"));
    assertNull(session.getStatus().get("gateway"));
  }

  @Test
  public void dispose_twice_isSafe() throws PosException {
    FakeAdapter adapter = initialize();

    session.dispose();
    session.dispose();

    assertEquals(1, adapter.disposeCount);
  }

  @Test
  public void dispose_whileInitializing_ignoresTheLateAnswer() throws PosException {
    Map<GatewayType, GatewayFactory.Provider> providers = new EnumMap<>(GatewayType.class);
    FakeAdapter slow = new FakeAdapter();
    slow.answerInitializeAtOnce = false;
    providers.put(GatewayType.SIM_PAY, () -> slow);
    session = new TerminalSession(new GatewayFactory(providers), scheduler, events::add);
    Recorder<Void> done = new Recorder<>();
    session.initialize(GatewayType.SIM_PAY, "T-01", TIMEOUT_MS, TerminalLanguage.PT_BR, done);

    session.dispose();
    slow.initializeCallback.onSuccess(null);

    assertEquals(0, done.calls());
    assertEquals(false, session.getStatus().get("initialized"));
    assertEquals(1, slow.disposeCount);
  }
}
