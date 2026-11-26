package dev.nrbedin.pos_payment_kit.core;

import androidx.annotation.NonNull;
import androidx.annotation.Nullable;
import java.util.HashMap;
import java.util.Map;

/** Outcome of a payment. Create it with the static factories. */
public final class PaymentResult implements ChannelValue {
  /** Wire values of the {@code status} field. */
  public enum Status {
    APPROVED("approved"),
    DECLINED("declined"),
    CANCELLED("cancelled"),
    TIMED_OUT("timedOut"),
    FAILED("failed");

    private final String wireName;

    Status(String wireName) {
      this.wireName = wireName;
    }

    @NonNull
    public String getWireName() {
      return wireName;
    }
  }

  private final Status status;
  @Nullable private final String transactionId;
  @Nullable private final String authorizationCode;
  @Nullable private final String cardBrand;
  @Nullable private final String maskedPan;
  @Nullable private final ErrorCode errorCode;
  @Nullable private final String message;

  private PaymentResult(
      Status status,
      @Nullable String transactionId,
      @Nullable String authorizationCode,
      @Nullable String cardBrand,
      @Nullable String maskedPan,
      @Nullable ErrorCode errorCode,
      @Nullable String message) {
    this.status = status;
    this.transactionId = transactionId;
    this.authorizationCode = authorizationCode;
    this.cardBrand = cardBrand;
    this.maskedPan = maskedPan;
    this.errorCode = errorCode;
    this.message = message;
  }

  /**
   * Approved payment. {@code maskedPan} must already be masked; card data is null for Pix.
   */
  @NonNull
  public static PaymentResult approved(
      @NonNull String transactionId,
      @NonNull String authorizationCode,
      @Nullable String cardBrand,
      @Nullable String maskedPan) {
    return new PaymentResult(
        Status.APPROVED, transactionId, authorizationCode, cardBrand, maskedPan, null, null);
  }

  @NonNull
  public static PaymentResult declined(@NonNull ErrorCode errorCode, @Nullable String message) {
    return new PaymentResult(Status.DECLINED, null, null, null, null, errorCode, message);
  }

  @NonNull
  public static PaymentResult cancelled(@Nullable String message) {
    return new PaymentResult(
        Status.CANCELLED, null, null, null, null, ErrorCode.CANCELLED_BY_CUSTOMER, message);
  }

  @NonNull
  public static PaymentResult timedOut(@Nullable String message) {
    return new PaymentResult(Status.TIMED_OUT, null, null, null, null, ErrorCode.TIMEOUT, message);
  }

  @NonNull
  public static PaymentResult failed(@NonNull ErrorCode errorCode, @Nullable String message) {
    return new PaymentResult(Status.FAILED, null, null, null, null, errorCode, message);
  }

  /**
   * Result for an error that ended the payment: {@code TIMEOUT} becomes timed out, anything else
   * becomes failed.
   */
  @NonNull
  public static PaymentResult fromError(@NonNull ErrorCode errorCode, @Nullable String message) {
    return errorCode == ErrorCode.TIMEOUT ? timedOut(message) : failed(errorCode, message);
  }

  @NonNull
  public Status getStatus() {
    return status;
  }

  @Nullable
  public String getTransactionId() {
    return transactionId;
  }

  @Nullable
  public String getAuthorizationCode() {
    return authorizationCode;
  }

  @Nullable
  public String getCardBrand() {
    return cardBrand;
  }

  @Nullable
  public String getMaskedPan() {
    return maskedPan;
  }

  @Nullable
  public ErrorCode getErrorCode() {
    return errorCode;
  }

  @Nullable
  public String getMessage() {
    return message;
  }

  /** Map returned by the {@code pay} method. Null fields are left out. */
  @NonNull
  @Override
  public Map<String, Object> toMap() {
    Map<String, Object> map = new HashMap<>();
    map.put("status", status.getWireName());
    putIfNotNull(map, "transactionId", transactionId);
    putIfNotNull(map, "authorizationCode", authorizationCode);
    putIfNotNull(map, "cardBrand", cardBrand);
    putIfNotNull(map, "maskedPan", maskedPan);
    putIfNotNull(map, "errorCode", errorCode == null ? null : errorCode.name());
    putIfNotNull(map, "message", message);
    return map;
  }

  static void putIfNotNull(Map<String, Object> map, String key, @Nullable Object value) {
    if (value != null) {
      map.put(key, value);
    }
  }

  @NonNull
  @Override
  public String toString() {
    return "PaymentResult" + toMap();
  }
}
