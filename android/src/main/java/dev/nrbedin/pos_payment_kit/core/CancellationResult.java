package dev.nrbedin.pos_payment_kit.core;

import androidx.annotation.NonNull;
import androidx.annotation.Nullable;
import java.util.HashMap;
import java.util.Map;

/** Outcome of cancelling (voiding) an approved payment. */
public final class CancellationResult implements ChannelValue {
  private final boolean cancelled;
  @Nullable private final ErrorCode errorCode;
  @Nullable private final String message;

  private CancellationResult(
      boolean cancelled, @Nullable ErrorCode errorCode, @Nullable String message) {
    this.cancelled = cancelled;
    this.errorCode = errorCode;
    this.message = message;
  }

  @NonNull
  public static CancellationResult cancelled(@Nullable String message) {
    return new CancellationResult(true, null, message);
  }

  @NonNull
  public static CancellationResult rejected(
      @NonNull ErrorCode errorCode, @Nullable String message) {
    return new CancellationResult(false, errorCode, message);
  }

  public boolean isCancelled() {
    return cancelled;
  }

  @Nullable
  public ErrorCode getErrorCode() {
    return errorCode;
  }

  @Nullable
  public String getMessage() {
    return message;
  }

  /** Map returned by the {@code cancel} method. Null fields are left out. */
  @NonNull
  @Override
  public Map<String, Object> toMap() {
    Map<String, Object> map = new HashMap<>();
    map.put("status", cancelled ? "cancelled" : "rejected");
    PaymentResult.putIfNotNull(map, "errorCode", errorCode == null ? null : errorCode.name());
    PaymentResult.putIfNotNull(map, "message", message);
    return map;
  }

  @NonNull
  @Override
  public String toString() {
    return "CancellationResult" + toMap();
  }
}
