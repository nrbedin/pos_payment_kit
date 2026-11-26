package dev.nrbedin.pos_payment_kit.util;

import androidx.annotation.NonNull;

/**
 * Picks the outcome of a simulated payment from the cents of the amount, like test cards in a
 * sandbox. The same amount always gives the same outcome.
 *
 * <table>
 *   <caption>Magic amounts</caption>
 *   <tr><th>Cents</th><th>Outcome</th></tr>
 *   <tr><td>,05</td><td>Declined: insufficient funds</td></tr>
 *   <tr><td>,13</td><td>The terminal never answers (timeout)</td></tr>
 *   <tr><td>,66</td><td>Terminal error</td></tr>
 *   <tr><td>,77</td><td>Cancelled by the customer</td></tr>
 *   <tr><td>any other</td><td>Approved</td></tr>
 * </table>
 */
public final class MagicAmountRules {
  /** Outcome of a simulated payment. */
  public enum Outcome {
    APPROVED,
    INSUFFICIENT_FUNDS,
    TIMEOUT,
    TERMINAL_ERROR,
    CANCELLED_BY_CUSTOMER
  }

  private MagicAmountRules() {}

  @NonNull
  public static Outcome outcomeFor(long amountInCents) {
    switch ((int) (amountInCents % 100)) {
      case 5:
        return Outcome.INSUFFICIENT_FUNDS;
      case 13:
        return Outcome.TIMEOUT;
      case 66:
        return Outcome.TERMINAL_ERROR;
      case 77:
        return Outcome.CANCELLED_BY_CUSTOMER;
      default:
        return Outcome.APPROVED;
    }
  }
}
