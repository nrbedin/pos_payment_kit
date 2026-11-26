package dev.nrbedin.pos_payment_kit.util;

import android.os.Handler;
import android.os.Looper;
import androidx.annotation.NonNull;
import dev.nrbedin.pos_payment_kit.core.TaskScheduler;

/** {@link TaskScheduler} that runs tasks on the Android main thread. */
public final class MainThreadPoster implements TaskScheduler {
  private final Handler handler = new Handler(Looper.getMainLooper());

  @Override
  public void post(@NonNull Runnable task) {
    handler.post(task);
  }

  @NonNull
  @Override
  public Cancellable postDelayed(@NonNull Runnable task, long delayMs) {
    handler.postDelayed(task, delayMs);
    return () -> handler.removeCallbacks(task);
  }
}
