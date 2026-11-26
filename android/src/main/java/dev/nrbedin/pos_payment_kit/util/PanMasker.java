package dev.nrbedin.pos_payment_kit.util;

import androidx.annotation.Nullable;

/** Masks card numbers (PAN) so only the last four digits are visible. */
public final class PanMasker {
  private static final int VISIBLE_DIGITS = 4;

  private PanMasker() {}

  /**
   * Returns {@code "**** **** **** 1234"} for {@code "4111111111111234"}. Spaces and dashes in the
   * input are ignored. Returns null for null, and only stars when there are too few digits.
   */
  @Nullable
  public static String mask(@Nullable String pan) {
    if (pan == null) {
      return null;
    }
    String digits = pan.replaceAll("[\\s-]", "");
    if (digits.length() <= VISIBLE_DIGITS) {
      return "****";
    }
    return "**** **** **** " + digits.substring(digits.length() - VISIBLE_DIGITS);
  }
}
