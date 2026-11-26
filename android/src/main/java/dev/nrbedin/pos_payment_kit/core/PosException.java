package dev.nrbedin.pos_payment_kit.core;

import androidx.annotation.NonNull;

/**
 * A command failed before it got a result. The plugin sends it to Dart as a {@code
 * PlatformException} with {@link #getCode()} as the code.
 */
public final class PosException extends Exception {
  private final ErrorCode code;

  public PosException(@NonNull ErrorCode code, @NonNull String message) {
    super(message);
    this.code = code;
  }

  @NonNull
  public ErrorCode getCode() {
    return code;
  }
}
