package dev.nrbedin.pos_payment_kit.util;

import android.util.Log;
import androidx.annotation.NonNull;
import androidx.annotation.Nullable;

/**
 * Logs with one tag and a reference (order id, transaction id or terminal id) in every line, so a
 * payment can be followed with {@code adb logcat -s PosPaymentKit}.
 *
 * <p>Never log a full card number: use {@link PanMasker} first.
 */
public final class PosLog {
  public static final String TAG = "PosPaymentKit";

  private PosLog() {}

  public static void i(@Nullable String reference, @NonNull String message) {
    Log.i(TAG, format(reference, message));
  }

  public static void w(@Nullable String reference, @NonNull String message) {
    Log.w(TAG, format(reference, message));
  }

  public static void e(
      @Nullable String reference, @NonNull String message, @Nullable Throwable error) {
    Log.e(TAG, format(reference, message), error);
  }

  private static String format(@Nullable String reference, String message) {
    return "[" + (reference == null ? "-" : reference) + "] " + message;
  }
}
