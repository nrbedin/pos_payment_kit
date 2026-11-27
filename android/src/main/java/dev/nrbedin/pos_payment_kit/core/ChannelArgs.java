package dev.nrbedin.pos_payment_kit.core;

import androidx.annotation.NonNull;
import androidx.annotation.Nullable;
import java.util.Map;

/**
 * Typed reads from the arguments map of a method call. A missing or wrong value throws {@code
 * INVALID_ARGUMENT}.
 */
public final class ChannelArgs {
  private final Map<?, ?> map;

  private ChannelArgs(Map<?, ?> map) {
    this.map = map;
  }

  /** Wraps the arguments of a method call, which must be a map. */
  @NonNull
  public static ChannelArgs of(@Nullable Object arguments) throws PosException {
    if (!(arguments instanceof Map)) {
      throw invalid("Expected a map of arguments");
    }
    return new ChannelArgs((Map<?, ?>) arguments);
  }

  /** Whether {@code key} has a non-null value. */
  public boolean has(@NonNull String key) {
    return map.get(key) != null;
  }

  /** Returns a non-blank string. */
  @NonNull
  public String requireString(@NonNull String key) throws PosException {
    Object value = map.get(key);
    if (!(value instanceof String) || ((String) value).trim().isEmpty()) {
      throw invalid("\"" + key + "\" must be a non-empty string");
    }
    return (String) value;
  }

  /** Returns a whole number. Dart ints arrive as Integer or Long. */
  public long requireLong(@NonNull String key) throws PosException {
    Object value = map.get(key);
    if (!(value instanceof Integer) && !(value instanceof Long)) {
      throw invalid("\"" + key + "\" must be an integer");
    }
    return ((Number) value).longValue();
  }

  /** Returns a whole number, or {@code fallback} when the key is missing. */
  public long optionalLong(@NonNull String key, long fallback) throws PosException {
    return map.get(key) == null ? fallback : requireLong(key);
  }

  private static PosException invalid(String message) {
    return new PosException(ErrorCode.INVALID_ARGUMENT, message);
  }
}
