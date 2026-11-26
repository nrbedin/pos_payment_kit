package dev.nrbedin.pos_payment_kit.core;

import androidx.annotation.NonNull;

/**
 * Receives the outcome of an asynchronous adapter call. Adapters may call it from any thread, and
 * must call exactly one of the two methods.
 *
 * @param <T> type of the value on success; {@code Void} (with a null value) when there is none
 */
public interface PaymentCallback<T> {
  void onSuccess(T value);

  void onError(@NonNull PosException error);
}
