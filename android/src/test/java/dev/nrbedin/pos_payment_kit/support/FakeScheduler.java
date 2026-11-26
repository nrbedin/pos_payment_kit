package dev.nrbedin.pos_payment_kit.support;

import androidx.annotation.NonNull;
import dev.nrbedin.pos_payment_kit.core.TaskScheduler;
import java.util.ArrayList;
import java.util.List;

/**
 * {@link TaskScheduler} for tests: {@link #post} runs the task at once, and delayed tasks run only
 * when the test moves the clock with {@link #advanceBy}.
 */
public final class FakeScheduler implements TaskScheduler {
  private static final class Delayed {
    final Runnable task;
    final long runAt;
    boolean cancelled;

    Delayed(Runnable task, long runAt) {
      this.task = task;
      this.runAt = runAt;
    }
  }

  private final List<Delayed> delayed = new ArrayList<>();
  private long now;

  @Override
  public void post(@NonNull Runnable task) {
    task.run();
  }

  @NonNull
  @Override
  public Cancellable postDelayed(@NonNull Runnable task, long delayMs) {
    Delayed entry = new Delayed(task, now + delayMs);
    delayed.add(entry);
    return () -> entry.cancelled = true;
  }

  /** Moves the clock and runs, in time order, the delayed tasks that are due. */
  public void advanceBy(long ms) {
    long target = now + ms;
    while (true) {
      Delayed next = null;
      for (Delayed entry : delayed) {
        if (!entry.cancelled && entry.runAt <= target && (next == null || entry.runAt < next.runAt)) {
          next = entry;
        }
      }
      if (next == null) {
        break;
      }
      delayed.remove(next);
      now = next.runAt;
      next.task.run();
    }
    now = target;
  }

  /** Number of delayed tasks that are still waiting to run. */
  public int pendingTasks() {
    int count = 0;
    for (Delayed entry : delayed) {
      if (!entry.cancelled) {
        count++;
      }
    }
    return count;
  }
}
