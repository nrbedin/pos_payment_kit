package dev.nrbedin.pos_payment_kit.gateways.simpay;

import static org.junit.Assert.assertEquals;
import static org.junit.Assert.assertNotEquals;
import static org.junit.Assert.assertNotNull;
import static org.junit.Assert.assertNull;
import static org.junit.Assert.assertThrows;
import static org.junit.Assert.assertTrue;

import dev.nrbedin.pos_payment_kit.gateways.simpay.SimPayFakeSdk.SaleResponse;
import java.util.concurrent.atomic.AtomicReference;
import org.junit.Before;
import org.junit.Test;

public class SimPayFakeSdkTest {
  private InstantDelay delay;
  private SimPayFakeSdk sdk;

  @Before
  public void setUp() throws Exception {
    delay = new InstantDelay();
    sdk = new SimPayFakeSdk(delay);
    sdk.open("T-01");
  }

  private SaleResponse sale(long cents) throws InterruptedException {
    return sdk.sale(cents, SimPayFakeSdk.PRODUCT_CREDIT, 1);
  }

  @Test
  public void sale_followsTheMagicAmounts() throws InterruptedException {
    assertEquals(SimPayFakeSdk.RC_APPROVED, sale(1000).responseCode);
    assertEquals(SimPayFakeSdk.RC_INSUFFICIENT_FUNDS, sale(1005).responseCode);
    assertEquals(SimPayFakeSdk.RC_NO_ANSWER, sale(1013).responseCode);
    assertEquals(SimPayFakeSdk.RC_TERMINAL_FAILURE, sale(1066).responseCode);
    assertEquals(SimPayFakeSdk.RC_CANCELLED_BY_USER, sale(1077).responseCode);
  }

  @Test
  public void sale_approved_hasANewNsuAndTheFullTestPan() throws InterruptedException {
    SaleResponse first = sale(1000);
    SaleResponse second = sale(2000);

    assertNotNull(first.authCode);
    assertEquals("Visa", first.brand);
    assertEquals(SimPayFakeSdk.CREDIT_PAN, first.pan); // The SDK returns it unmasked.
    assertNotEquals(first.nsu, second.nsu);
  }

  @Test
  public void sale_pix_hasNoCardData() throws InterruptedException {
    SaleResponse response = sdk.sale(1000, SimPayFakeSdk.PRODUCT_PIX, 1);

    assertEquals(SimPayFakeSdk.RC_APPROVED, response.responseCode);
    assertNull(response.brand);
    assertNull(response.pan);
  }

  @Test
  public void sale_hangsForATimeoutAmount() throws InterruptedException {
    sale(1013);

    assertTrue(delay.waitedMs >= SimPayFakeSdk.HANG_MS);
  }

  @Test
  public void sale_beforeOpen_fails() throws InterruptedException {
    SimPayFakeSdk closed = new SimPayFakeSdk(delay);

    assertEquals(
        SimPayFakeSdk.RC_TERMINAL_FAILURE,
        closed.sale(1000, SimPayFakeSdk.PRODUCT_DEBIT, 1).responseCode);
  }

  @Test
  public void open_withABlankTerminalId_fails() {
    assertThrows(SimPayFakeSdk.SimPayException.class, () -> sdk.open(" "));
  }

  @Test
  public void voidSale_cancelsOnceAndKnowsUnknownNsus() throws InterruptedException {
    String nsu = sale(1000).nsu;

    assertEquals(SimPayFakeSdk.RC_APPROVED, sdk.voidSale(nsu));
    assertEquals(SimPayFakeSdk.RC_ALREADY_VOIDED, sdk.voidSale(nsu));
    assertEquals(SimPayFakeSdk.RC_NOT_FOUND, sdk.voidSale("999999"));
  }

  @Test
  public void declinedSales_cannotBeVoided() throws InterruptedException {
    assertNull(sale(1005).nsu);
  }

  @Test(timeout = 5_000)
  public void abort_wakesABlockedSaleOnAnotherThread() throws Exception {
    SimPayFakeSdk real = new SimPayFakeSdk(new SimPayFakeSdk.SleepingDelay());
    real.open("T-01");
    AtomicReference<SaleResponse> response = new AtomicReference<>();
    Thread worker =
        new Thread(
            () -> {
              try {
                response.set(real.sale(1013, SimPayFakeSdk.PRODUCT_CREDIT, 1));
              } catch (InterruptedException e) {
                Thread.currentThread().interrupt();
              }
            });
    worker.start();

    Thread.sleep(100);
    real.abort();
    worker.join();

    assertEquals(SimPayFakeSdk.RC_ABORTED, response.get().responseCode);
  }
}
