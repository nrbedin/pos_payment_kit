package dev.nrbedin.pos_payment_kit.support;

import androidx.annotation.NonNull;
import dev.nrbedin.pos_payment_kit.core.PaymentCallback;
import dev.nrbedin.pos_payment_kit.core.PosException;
import java.util.ArrayList;
import java.util.List;

/** {@link PaymentCallback} that records every answer, to check it came exactly once. */
public final class Recorder<T> implements PaymentCallback<T> {
  public final List<T> values = new ArrayList<>();
  public final List<PosException> errors = new ArrayList<>();

  @Override
  public void onSuccess(T value) {
    values.add(value);
  }

  @Override
  public void onError(@NonNull PosException error) {
    errors.add(error);
  }

  /** Total number of answers. */
  public int calls() {
    return values.size() + errors.size();
  }

  /** The only success value; fails if there is not exactly one answer. */
  public T single() {
    if (calls() != 1 || values.isEmpty()) {
      throw new AssertionError("Expected one success, got " + values + " and " + errors);
    }
    return values.get(0);
  }
}
