package dev.nrbedin.pos_payment_kit.core;

import androidx.annotation.NonNull;
import androidx.annotation.Nullable;

/** How the customer pays. The wire name matches the Dart {@code PaymentMethod} names. */
public enum PaymentMethod {
  CREDIT("credit"),
  DEBIT("debit"),
  VOUCHER("voucher"),
  PIX("pix");

  private final String wireName;

  PaymentMethod(String wireName) {
    this.wireName = wireName;
  }

  @NonNull
  public String getWireName() {
    return wireName;
  }

  /** Returns the method for {@code wireName}, or throws {@code INVALID_ARGUMENT}. */
  @NonNull
  public static PaymentMethod fromWireName(@Nullable String wireName) throws PosException {
    for (PaymentMethod method : values()) {
      if (method.wireName.equals(wireName)) {
        return method;
      }
    }
    throw new PosException(ErrorCode.INVALID_ARGUMENT, "Unknown payment method: " + wireName);
  }
}
