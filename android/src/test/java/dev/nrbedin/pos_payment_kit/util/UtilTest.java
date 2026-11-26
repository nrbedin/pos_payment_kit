package dev.nrbedin.pos_payment_kit.util;

import static org.junit.Assert.assertEquals;
import static org.junit.Assert.assertNull;

import dev.nrbedin.pos_payment_kit.util.MagicAmountRules.Outcome;
import org.junit.Test;

public class UtilTest {
  @Test
  public void magicAmounts_pickTheOutcomeFromTheCents() {
    assertEquals(Outcome.APPROVED, MagicAmountRules.outcomeFor(1000));
    assertEquals(Outcome.APPROVED, MagicAmountRules.outcomeFor(1004));
    assertEquals(Outcome.INSUFFICIENT_FUNDS, MagicAmountRules.outcomeFor(1005));
    assertEquals(Outcome.TIMEOUT, MagicAmountRules.outcomeFor(1013));
    assertEquals(Outcome.TERMINAL_ERROR, MagicAmountRules.outcomeFor(1066));
    assertEquals(Outcome.CANCELLED_BY_CUSTOMER, MagicAmountRules.outcomeFor(1077));
  }

  @Test
  public void magicAmounts_otherCentsAreApproved() {
    assertEquals(Outcome.APPROVED, MagicAmountRules.outcomeFor(1050));
    assertEquals(Outcome.APPROVED, MagicAmountRules.outcomeFor(99));
    assertEquals(Outcome.INSUFFICIENT_FUNDS, MagicAmountRules.outcomeFor(5));
  }

  @Test
  public void panMasker_keepsOnlyTheLastFourDigits() {
    assertEquals("**** **** **** 1234", PanMasker.mask("4111111111111234"));
    assertEquals("**** **** **** 9876", PanMasker.mask("5500 0000 0000 9876"));
    assertEquals("**** **** **** 4321", PanMasker.mask("6011-0000-0000-4321"));
  }

  @Test
  public void panMasker_handlesShortAndNullValues() {
    assertEquals("****", PanMasker.mask("123"));
    assertNull(PanMasker.mask(null));
  }
}
