package dev.nrbedin.pos_payment_kit.core;

import androidx.annotation.NonNull;

/** Receives terminal messages while a payment runs. Adapters may call it from any thread. */
public interface PaymentEventSink {
  void emit(@NonNull PaymentEvent event);
}
