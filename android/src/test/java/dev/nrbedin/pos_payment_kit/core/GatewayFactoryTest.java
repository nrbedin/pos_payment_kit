package dev.nrbedin.pos_payment_kit.core;

import static org.junit.Assert.assertNotSame;
import static org.junit.Assert.assertTrue;

import dev.nrbedin.pos_payment_kit.gateways.novapay.NovaPayAdapter;
import dev.nrbedin.pos_payment_kit.gateways.simpay.SimPayAdapter;
import org.junit.Test;

public class GatewayFactoryTest {
  @Test
  public void defaultFactory_createsEveryGateway() throws PosException {
    GatewayFactory factory = GatewayFactory.createDefault();

    GatewayAdapter simPay = factory.create(GatewayType.SIM_PAY);
    GatewayAdapter novaPay = factory.create(GatewayType.NOVA_PAY);

    assertTrue(simPay instanceof SimPayAdapter);
    assertTrue(novaPay instanceof NovaPayAdapter);
    simPay.dispose();
    novaPay.dispose();
  }

  @Test
  public void defaultFactory_createsANewAdapterEachTime() throws PosException {
    GatewayFactory factory = GatewayFactory.createDefault();

    GatewayAdapter first = factory.create(GatewayType.SIM_PAY);
    GatewayAdapter second = factory.create(GatewayType.SIM_PAY);

    assertNotSame(first, second);
    first.dispose();
    second.dispose();
  }
}
