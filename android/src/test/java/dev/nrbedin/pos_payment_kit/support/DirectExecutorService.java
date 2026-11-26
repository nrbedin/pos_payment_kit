package dev.nrbedin.pos_payment_kit.support;

import androidx.annotation.NonNull;
import java.util.Collections;
import java.util.List;
import java.util.concurrent.AbstractExecutorService;
import java.util.concurrent.RejectedExecutionException;
import java.util.concurrent.TimeUnit;

/** Executor for tests that runs each task at once, on the calling thread. */
public final class DirectExecutorService extends AbstractExecutorService {
  private boolean shutdown;

  @Override
  public void execute(@NonNull Runnable command) {
    if (shutdown) {
      throw new RejectedExecutionException("Executor is shut down");
    }
    command.run();
  }

  @Override
  public void shutdown() {
    shutdown = true;
  }

  @NonNull
  @Override
  public List<Runnable> shutdownNow() {
    shutdown = true;
    return Collections.emptyList();
  }

  @Override
  public boolean isShutdown() {
    return shutdown;
  }

  @Override
  public boolean isTerminated() {
    return shutdown;
  }

  @Override
  public boolean awaitTermination(long timeout, @NonNull TimeUnit unit) {
    return true;
  }
}
