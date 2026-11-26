package dev.nrbedin.pos_payment_kit.core;

import androidx.annotation.NonNull;

/**
 * Runs tasks on one thread, now or later. In the app it is the main thread ({@code
 * MainThreadPoster}); tests use a fake with a manual clock.
 */
public interface TaskScheduler {
  /** A task that can be cancelled before it runs. */
  interface Cancellable {
    void cancel();
  }

  void post(@NonNull Runnable task);

  @NonNull
  Cancellable postDelayed(@NonNull Runnable task, long delayMs);
}
