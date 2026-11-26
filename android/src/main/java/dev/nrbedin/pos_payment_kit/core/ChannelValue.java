package dev.nrbedin.pos_payment_kit.core;

import androidx.annotation.NonNull;
import java.util.Map;

/** A value the plugin sends to Dart as a map. */
public interface ChannelValue {
  @NonNull
  Map<String, Object> toMap();
}
