package dev.nrbedin.pos_payment_kit.core;

import androidx.annotation.NonNull;
import androidx.annotation.Nullable;
import java.util.HashMap;
import java.util.Map;

/** A message from the terminal while a payment runs. Sent to Dart on the event channel. */
public final class PaymentEvent implements ChannelValue {
  /** Wire values of the {@code type} field. */
  public enum Type {
    DISPLAY("display"),
    PROCESSING("processing"),
    CARD_READ("cardRead"),
    FINISHED("finished");

    private final String wireName;

    Type(String wireName) {
      this.wireName = wireName;
    }

    @NonNull
    public String getWireName() {
      return wireName;
    }
  }

  private final Type type;
  @Nullable private final String message;
  @Nullable private final String orderId;
  private final long timestamp;

  public PaymentEvent(
      @NonNull Type type, @Nullable String message, @Nullable String orderId, long timestamp) {
    this.type = type;
    this.message = message;
    this.orderId = orderId;
    this.timestamp = timestamp;
  }

  /** Text shown on the terminal, sent now. */
  @NonNull
  public static PaymentEvent display(@NonNull String orderId, @NonNull String message) {
    return new PaymentEvent(Type.DISPLAY, message, orderId, System.currentTimeMillis());
  }

  /** The terminal started sending the payment to the gateway. */
  @NonNull
  public static PaymentEvent processing(@NonNull String orderId) {
    return new PaymentEvent(Type.PROCESSING, null, orderId, System.currentTimeMillis());
  }

  /** The terminal read the card. */
  @NonNull
  public static PaymentEvent cardRead(@NonNull String orderId, @Nullable String message) {
    return new PaymentEvent(Type.CARD_READ, message, orderId, System.currentTimeMillis());
  }

  /** The payment finished. Sent by {@link TerminalSession}, not by the adapters. */
  @NonNull
  public static PaymentEvent finished(@NonNull String orderId) {
    return new PaymentEvent(Type.FINISHED, null, orderId, System.currentTimeMillis());
  }

  @NonNull
  public Type getType() {
    return type;
  }

  @Nullable
  public String getMessage() {
    return message;
  }

  @Nullable
  public String getOrderId() {
    return orderId;
  }

  public long getTimestamp() {
    return timestamp;
  }

  /** Map sent on the event channel. Null fields are left out. */
  @NonNull
  @Override
  public Map<String, Object> toMap() {
    Map<String, Object> map = new HashMap<>();
    map.put("type", type.getWireName());
    map.put("timestamp", timestamp);
    PaymentResult.putIfNotNull(map, "message", message);
    PaymentResult.putIfNotNull(map, "orderId", orderId);
    return map;
  }

  @NonNull
  @Override
  public String toString() {
    return "PaymentEvent" + toMap();
  }
}
