package dev.nrbedin.pos_payment_kit.gateways.simpay;

/**
 * {@link SimPayFakeSdk.Delay} that never waits. Set {@link #aborted} to act as if {@code abort()}
 * ran during the wait; unlike the real delay, {@link #reset()} keeps it.
 */
final class InstantDelay implements SimPayFakeSdk.Delay {
  boolean aborted;
  long waitedMs;

  @Override
  public boolean await(long ms) {
    waitedMs += ms;
    return aborted;
  }

  @Override
  public void wake() {
    aborted = true;
  }

  @Override
  public void reset() {}
}
