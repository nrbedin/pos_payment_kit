package dev.nrbedin.pos_payment_kit.core;

import androidx.annotation.NonNull;
import dev.nrbedin.pos_payment_kit.gateways.novapay.NovaPayAdapter;
import dev.nrbedin.pos_payment_kit.gateways.novapay.NovaPayFakeSdk;
import dev.nrbedin.pos_payment_kit.gateways.simpay.SimPayAdapter;
import dev.nrbedin.pos_payment_kit.gateways.simpay.SimPayFakeSdk;
import java.util.EnumMap;
import java.util.Map;
import java.util.concurrent.Executors;

/** Creates the adapter of a gateway. Each {@code initialize} gets a new adapter. */
public final class GatewayFactory {
  /** Creates one adapter. */
  public interface Provider {
    @NonNull
    GatewayAdapter create();
  }

  private final Map<GatewayType, Provider> providers;

  public GatewayFactory(@NonNull Map<GatewayType, Provider> providers) {
    this.providers = new EnumMap<>(GatewayType.class);
    this.providers.putAll(providers);
  }

  /** Factory with the gateways that ship with the plugin. */
  @NonNull
  public static GatewayFactory createDefault() {
    Map<GatewayType, Provider> providers = new EnumMap<>(GatewayType.class);
    providers.put(
        GatewayType.SIM_PAY,
        () ->
            new SimPayAdapter(
                new SimPayFakeSdk(new SimPayFakeSdk.SleepingDelay()),
                Executors.newSingleThreadExecutor(runnable -> new Thread(runnable, "SimPay"))));
    providers.put(
        GatewayType.NOVA_PAY,
        () -> new NovaPayAdapter(new NovaPayFakeSdk(NovaPayFakeSdk.backgroundScheduler())));
    return new GatewayFactory(providers);
  }

  /** Returns a new adapter for {@code type}, or throws {@code UNKNOWN_GATEWAY}. */
  @NonNull
  public GatewayAdapter create(@NonNull GatewayType type) throws PosException {
    Provider provider = providers.get(type);
    if (provider == null) {
      throw new PosException(
          ErrorCode.UNKNOWN_GATEWAY, "Gateway not available: " + type.getWireName());
    }
    return provider.create();
  }
}
