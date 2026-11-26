package dev.nrbedin.pos_payment_kit.core;

import static org.junit.Assert.assertEquals;
import static org.junit.Assert.assertFalse;
import static org.junit.Assert.assertThrows;

import java.util.HashMap;
import java.util.Map;
import org.junit.Test;

/** Request parsing and the maps sent back to Dart. */
public class ChannelModelsTest {
  private static Map<String, Object> payArgs() {
    Map<String, Object> args = new HashMap<>();
    args.put("amountInCents", 2590);
    args.put("method", "credit");
    args.put("installments", 3);
    args.put("orderId", "order-42");
    return args;
  }

  private static ErrorCode errorOf(Map<String, Object> args) {
    return assertThrows(PosException.class, () -> PaymentRequest.fromArguments(args)).getCode();
  }

  @Test
  public void paymentRequest_readsTheArguments() throws PosException {
    PaymentRequest request = PaymentRequest.fromArguments(payArgs());

    assertEquals(2590, request.getAmountInCents());
    assertEquals(PaymentMethod.CREDIT, request.getMethod());
    assertEquals(3, request.getInstallments());
    assertEquals("order-42", request.getOrderId());
  }

  @Test
  public void paymentRequest_acceptsLongAmounts() throws PosException {
    Map<String, Object> args = payArgs();
    args.put("amountInCents", 10_000_000_000L);

    assertEquals(10_000_000_000L, PaymentRequest.fromArguments(args).getAmountInCents());
  }

  @Test
  public void paymentRequest_rejectsInvalidArguments() {
    Map<String, Object> args = payArgs();
    args.put("amountInCents", 0);
    assertEquals(ErrorCode.INVALID_ARGUMENT, errorOf(args));

    args = payArgs();
    args.put("method", "cash");
    assertEquals(ErrorCode.INVALID_ARGUMENT, errorOf(args));

    args = payArgs();
    args.put("method", "debit"); // Debit with 3 installments.
    assertEquals(ErrorCode.INVALID_ARGUMENT, errorOf(args));

    args = payArgs();
    args.put("installments", 13);
    assertEquals(ErrorCode.INVALID_ARGUMENT, errorOf(args));

    args = payArgs();
    args.remove("orderId");
    assertEquals(ErrorCode.INVALID_ARGUMENT, errorOf(args));

    args = payArgs();
    args.put("amountInCents", "2590");
    assertEquals(ErrorCode.INVALID_ARGUMENT, errorOf(args));

    assertEquals(
        ErrorCode.INVALID_ARGUMENT,
        assertThrows(PosException.class, () -> PaymentRequest.fromArguments(null)).getCode());
  }

  @Test
  public void gatewayType_readsWireNames() throws PosException {
    assertEquals(GatewayType.SIM_PAY, GatewayType.fromWireName("simPay"));
    assertEquals(GatewayType.NOVA_PAY, GatewayType.fromWireName("novaPay"));
    assertEquals(
        ErrorCode.UNKNOWN_GATEWAY,
        assertThrows(PosException.class, () -> GatewayType.fromWireName("other")).getCode());
  }

  @Test
  public void paymentResult_approvedMap_hasCardDataAndNoErrorFields() {
    Map<String, Object> map =
        PaymentResult.approved("tx-1", "A1B2C3", "Visa", "**** **** **** 1234").toMap();

    assertEquals("approved", map.get("status"));
    assertEquals("tx-1", map.get("transactionId"));
    assertEquals("A1B2C3", map.get("authorizationCode"));
    assertEquals("Visa", map.get("cardBrand"));
    assertEquals("**** **** **** 1234", map.get("maskedPan"));
    assertFalse(map.containsKey("errorCode"));
    assertFalse(map.containsKey("message"));
  }

  @Test
  public void paymentResult_otherMaps_useTheDartStatusNames() {
    assertEquals(
        "INSUFFICIENT_FUNDS",
        PaymentResult.declined(ErrorCode.INSUFFICIENT_FUNDS, "No funds").toMap().get("errorCode"));
    assertEquals("cancelled", PaymentResult.cancelled(null).toMap().get("status"));
    assertEquals("timedOut", PaymentResult.timedOut(null).toMap().get("status"));
    assertEquals(
        "failed", PaymentResult.failed(ErrorCode.TERMINAL_ERROR, null).toMap().get("status"));
  }

  @Test
  public void paymentResult_fromError_mapsTimeoutToTimedOut() {
    assertEquals(
        PaymentResult.Status.TIMED_OUT,
        PaymentResult.fromError(ErrorCode.TIMEOUT, "Late").getStatus());
    assertEquals(
        PaymentResult.Status.FAILED,
        PaymentResult.fromError(ErrorCode.TERMINAL_ERROR, "Broken").getStatus());
  }

  @Test
  public void cancellationResult_maps() {
    assertEquals("cancelled", CancellationResult.cancelled("Done").toMap().get("status"));

    Map<String, Object> rejected =
        CancellationResult.rejected(ErrorCode.ALREADY_CANCELLED, "Already cancelled").toMap();
    assertEquals("rejected", rejected.get("status"));
    assertEquals("ALREADY_CANCELLED", rejected.get("errorCode"));
  }

  @Test
  public void paymentEvent_map_hasTypeOrderIdAndTimestamp() {
    Map<String, Object> map = new PaymentEvent(PaymentEvent.Type.CARD_READ, null, "o-1", 42L).toMap();

    assertEquals("cardRead", map.get("type"));
    assertEquals("o-1", map.get("orderId"));
    assertEquals(42L, map.get("timestamp"));
    assertFalse(map.containsKey("message"));
  }

  @Test
  public void gatewayFactory_throwsUnknownGatewayForAMissingProvider() {
    GatewayFactory factory = new GatewayFactory(new HashMap<>());

    assertEquals(
        ErrorCode.UNKNOWN_GATEWAY,
        assertThrows(PosException.class, () -> factory.create(GatewayType.NOVA_PAY)).getCode());
  }
}
