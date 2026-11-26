package dev.nrbedin.pos_payment_kit.gateways.simpay;

import static org.junit.Assert.assertEquals;
import static org.junit.Assert.assertFalse;
import static org.junit.Assert.assertNull;
import static org.junit.Assert.assertTrue;

import dev.nrbedin.pos_payment_kit.core.CancellationResult;
import dev.nrbedin.pos_payment_kit.core.ErrorCode;
import dev.nrbedin.pos_payment_kit.core.GatewayFactory;
import dev.nrbedin.pos_payment_kit.core.GatewayType;
import dev.nrbedin.pos_payment_kit.core.PaymentEvent;
import dev.nrbedin.pos_payment_kit.core.PaymentMethod;
import dev.nrbedin.pos_payment_kit.core.PaymentRequest;
import dev.nrbedin.pos_payment_kit.core.PaymentResult;
import dev.nrbedin.pos_payment_kit.core.PosException;
import dev.nrbedin.pos_payment_kit.support.DirectExecutorService;
import dev.nrbedin.pos_payment_kit.support.Recorder;
import java.util.ArrayList;
import java.util.List;
import org.junit.Before;
import org.junit.Test;

public class SimPayAdapterTest {
  private InstantDelay delay;
  private DirectExecutorService executor;
  private SimPayAdapter adapter;
  private final List<PaymentEvent> events = new ArrayList<>();

  @Before
  public void setUp() {
    delay = new InstantDelay();
    executor = new DirectExecutorService();
    adapter = new SimPayAdapter(new SimPayFakeSdk(delay), executor);
    Recorder<Void> opened = new Recorder<>();
    adapter.initialize("T-01", opened);
    assertEquals(1, opened.values.size());
  }

  private PaymentResult pay(long cents, PaymentMethod method) throws PosException {
    Recorder<PaymentResult> result = new Recorder<>();
    adapter.pay(new PaymentRequest(cents, method, 1, "order-1"), events::add, result);
    return result.single();
  }

  private CancellationResult cancel(String transactionId) {
    Recorder<CancellationResult> result = new Recorder<>();
    adapter.cancel(transactionId, result);
    return result.single();
  }

  @Test
  public void initialize_withABlankTerminalId_reportsTerminalError() {
    SimPayAdapter other = new SimPayAdapter(new SimPayFakeSdk(delay), new DirectExecutorService());
    Recorder<Void> opened = new Recorder<>();

    other.initialize(" ", opened);

    assertEquals(ErrorCode.TERMINAL_ERROR, opened.errors.get(0).getCode());
  }

  @Test
  public void pay_approved_masksThePanAndPrefixesTheTransactionId() throws PosException {
    PaymentResult result = pay(1000, PaymentMethod.CREDIT);

    assertEquals(PaymentResult.Status.APPROVED, result.getStatus());
    assertTrue(result.getTransactionId().startsWith(SimPayAdapter.TRANSACTION_PREFIX));
    assertEquals("Visa", result.getCardBrand());
    assertEquals("**** **** **** 1111", result.getMaskedPan());
    assertFalse(result.toMap().toString().contains(SimPayFakeSdk.CREDIT_PAN));
  }

  @Test
  public void pay_sendsOneProcessingEvent() throws PosException {
    pay(1000, PaymentMethod.DEBIT);

    assertEquals(1, events.size());
    assertEquals(PaymentEvent.Type.PROCESSING, events.get(0).getType());
    assertEquals("order-1", events.get(0).getOrderId());
  }

  @Test
  public void pay_pix_hasNoCardData() throws PosException {
    PaymentResult result = pay(1000, PaymentMethod.PIX);

    assertEquals(PaymentResult.Status.APPROVED, result.getStatus());
    assertNull(result.getCardBrand());
    assertNull(result.getMaskedPan());
  }

  @Test
  public void pay_mapsEverySimPayCodeToThePluginModel() throws PosException {
    PaymentResult declined = pay(1005, PaymentMethod.DEBIT);
    assertEquals(PaymentResult.Status.DECLINED, declined.getStatus());
    assertEquals(ErrorCode.INSUFFICIENT_FUNDS, declined.getErrorCode());

    assertEquals(PaymentResult.Status.TIMED_OUT, pay(1013, PaymentMethod.DEBIT).getStatus());

    PaymentResult failed = pay(1066, PaymentMethod.DEBIT);
    assertEquals(PaymentResult.Status.FAILED, failed.getStatus());
    assertEquals(ErrorCode.TERMINAL_ERROR, failed.getErrorCode());

    assertEquals(PaymentResult.Status.CANCELLED, pay(1077, PaymentMethod.DEBIT).getStatus());
  }

  @Test
  public void pay_abortedWhileWaiting_reportsFailed() throws PosException {
    delay.aborted = true; // As if the session called abort() during the sale.

    PaymentResult result = pay(1000, PaymentMethod.DEBIT);

    assertEquals(PaymentResult.Status.FAILED, result.getStatus());
  }

  @Test
  public void cancel_voidsAnApprovedPaymentOnce() throws PosException {
    String transactionId = pay(1000, PaymentMethod.CREDIT).getTransactionId();

    assertTrue(cancel(transactionId).isCancelled());
    assertEquals(ErrorCode.ALREADY_CANCELLED, cancel(transactionId).getErrorCode());
  }

  @Test
  public void cancel_unknownOrForeignTransactions_areNotFound() {
    assertEquals(ErrorCode.TRANSACTION_NOT_FOUND, cancel("SP-999999").getErrorCode());
    assertEquals(ErrorCode.TRANSACTION_NOT_FOUND, cancel("NP-000001").getErrorCode());
  }

  @Test
  public void afterDispose_callsReportNotInitialized() throws PosException {
    adapter.dispose();
    Recorder<PaymentResult> result = new Recorder<>();

    adapter.pay(new PaymentRequest(1000, PaymentMethod.DEBIT, 1, "order-1"), events::add, result);

    assertTrue(executor.isShutdown());
    assertEquals(ErrorCode.NOT_INITIALIZED, result.errors.get(0).getCode());
  }

  @Test
  public void defaultFactory_createsSimPayAndNotNovaPayYet() throws PosException {
    GatewayFactory factory = GatewayFactory.createDefault();

    assertTrue(factory.create(GatewayType.SIM_PAY) instanceof SimPayAdapter);
    try {
      factory.create(GatewayType.NOVA_PAY);
      throw new AssertionError("NovaPay should not be available yet");
    } catch (PosException e) {
      assertEquals(ErrorCode.UNKNOWN_GATEWAY, e.getCode());
    }
  }
}
