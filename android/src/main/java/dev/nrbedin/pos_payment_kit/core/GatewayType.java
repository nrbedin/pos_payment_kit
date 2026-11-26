package dev.nrbedin.pos_payment_kit.core;

import androidx.annotation.NonNull;
import androidx.annotation.Nullable;

/** Gateways the plugin knows. The wire name matches the Dart {@code GatewayType} names. */
public enum GatewayType {
  SIM_PAY("simPay"),
  NOVA_PAY("novaPay");

  private final String wireName;

  GatewayType(String wireName) {
    this.wireName = wireName;
  }

  @NonNull
  public String getWireName() {
    return wireName;
  }

  /** Returns the gateway for {@code wireName}, or throws {@code UNKNOWN_GATEWAY}. */
  @NonNull
  public static GatewayType fromWireName(@Nullable String wireName) throws PosException {
    for (GatewayType type : values()) {
      if (type.wireName.equals(wireName)) {
        return type;
      }
    }
    throw new PosException(ErrorCode.UNKNOWN_GATEWAY, "Unknown gateway: " + wireName);
  }
}
