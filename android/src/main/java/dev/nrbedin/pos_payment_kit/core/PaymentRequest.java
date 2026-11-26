package dev.nrbedin.pos_payment_kit.core;

import androidx.annotation.NonNull;
import androidx.annotation.Nullable;

/** A payment to run on the terminal. */
public final class PaymentRequest {
  public static final int MAX_INSTALLMENTS = 12;

  private final long amountInCents;
  private final PaymentMethod method;
  private final int installments;
  private final String orderId;

  public PaymentRequest(
      long amountInCents, @NonNull PaymentMethod method, int installments, @NonNull String orderId)
      throws PosException {
    if (amountInCents <= 0) {
      throw invalid("amountInCents must be greater than zero");
    }
    if (installments < 1 || installments > MAX_INSTALLMENTS) {
      throw invalid("installments must be between 1 and " + MAX_INSTALLMENTS);
    }
    if (installments > 1 && method != PaymentMethod.CREDIT) {
      throw invalid("only credit payments can have installments");
    }
    if (orderId.trim().isEmpty()) {
      throw invalid("orderId must not be empty");
    }
    this.amountInCents = amountInCents;
    this.method = method;
    this.installments = installments;
    this.orderId = orderId;
  }

  /** Reads the arguments of the {@code pay} method. */
  @NonNull
  public static PaymentRequest fromArguments(@Nullable Object arguments) throws PosException {
    ChannelArgs args = ChannelArgs.of(arguments);
    long installments = args.requireLong("installments");
    if (installments > Integer.MAX_VALUE) {
      throw invalid("installments is too large");
    }
    return new PaymentRequest(
        args.requireLong("amountInCents"),
        PaymentMethod.fromWireName(args.requireString("method")),
        (int) installments,
        args.requireString("orderId"));
  }

  public long getAmountInCents() {
    return amountInCents;
  }

  @NonNull
  public PaymentMethod getMethod() {
    return method;
  }

  public int getInstallments() {
    return installments;
  }

  @NonNull
  public String getOrderId() {
    return orderId;
  }

  private static PosException invalid(String message) {
    return new PosException(ErrorCode.INVALID_ARGUMENT, message);
  }
}
