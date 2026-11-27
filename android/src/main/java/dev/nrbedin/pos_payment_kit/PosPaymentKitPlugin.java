package dev.nrbedin.pos_payment_kit;

import androidx.annotation.NonNull;
import androidx.annotation.Nullable;
import androidx.annotation.VisibleForTesting;
import dev.nrbedin.pos_payment_kit.core.ChannelArgs;
import dev.nrbedin.pos_payment_kit.core.ChannelValue;
import dev.nrbedin.pos_payment_kit.core.GatewayFactory;
import dev.nrbedin.pos_payment_kit.core.GatewayType;
import dev.nrbedin.pos_payment_kit.core.PaymentCallback;
import dev.nrbedin.pos_payment_kit.core.PaymentEvent;
import dev.nrbedin.pos_payment_kit.core.PaymentEventSink;
import dev.nrbedin.pos_payment_kit.core.PaymentRequest;
import dev.nrbedin.pos_payment_kit.core.PosException;
import dev.nrbedin.pos_payment_kit.core.TerminalLanguage;
import dev.nrbedin.pos_payment_kit.core.TerminalSession;
import dev.nrbedin.pos_payment_kit.util.MainThreadPoster;
import io.flutter.embedding.engine.plugins.FlutterPlugin;
import io.flutter.plugin.common.EventChannel;
import io.flutter.plugin.common.MethodCall;
import io.flutter.plugin.common.MethodChannel;
import io.flutter.plugin.common.MethodChannel.MethodCallHandler;
import io.flutter.plugin.common.MethodChannel.Result;

/**
 * Entry point of the plugin. Registers the method channel (commands) and the event channel
 * (terminal messages), and forwards each command to a {@link TerminalSession}.
 *
 * <p>Flutter calls every method here on the main thread, and the session answers on the main
 * thread too, so channel replies never cross threads.
 */
public class PosPaymentKitPlugin
    implements FlutterPlugin, MethodCallHandler, EventChannel.StreamHandler {
  static final String METHOD_CHANNEL = "dev.nrbedin/pos_payment_kit";
  static final String EVENT_CHANNEL = "dev.nrbedin/pos_payment_kit/events";

  /** Creates the session; tests replace it to use fake threads and gateways. */
  @VisibleForTesting
  interface SessionFactory {
    @NonNull
    TerminalSession create(@NonNull PaymentEventSink events);
  }

  private final SessionFactory sessionFactory;
  @Nullable private MethodChannel methodChannel;
  @Nullable private EventChannel eventChannel;
  @Nullable private EventChannel.EventSink eventSink;
  @Nullable private TerminalSession session;

  public PosPaymentKitPlugin() {
    this(
        events -> new TerminalSession(GatewayFactory.createDefault(), new MainThreadPoster(), events));
  }

  @VisibleForTesting
  PosPaymentKitPlugin(@NonNull SessionFactory sessionFactory) {
    this.sessionFactory = sessionFactory;
  }

  @Override
  public void onAttachedToEngine(@NonNull FlutterPluginBinding binding) {
    methodChannel = new MethodChannel(binding.getBinaryMessenger(), METHOD_CHANNEL);
    methodChannel.setMethodCallHandler(this);
    eventChannel = new EventChannel(binding.getBinaryMessenger(), EVENT_CHANNEL);
    eventChannel.setStreamHandler(this);
  }

  @Override
  public void onDetachedFromEngine(@NonNull FlutterPluginBinding binding) {
    if (session != null) {
      session.dispose();
      session = null;
    }
    if (methodChannel != null) {
      methodChannel.setMethodCallHandler(null);
      methodChannel = null;
    }
    if (eventChannel != null) {
      eventChannel.setStreamHandler(null);
      eventChannel = null;
    }
    eventSink = null;
  }

  @Override
  public void onListen(@Nullable Object arguments, @NonNull EventChannel.EventSink events) {
    eventSink = events;
  }

  @Override
  public void onCancel(@Nullable Object arguments) {
    eventSink = null;
  }

  @Override
  public void onMethodCall(@NonNull MethodCall call, @NonNull Result result) {
    try {
      switch (call.method) {
        case "initialize":
          initialize(call, result);
          break;
        case "pay":
          session().pay(PaymentRequest.fromArguments(call.arguments), replyWith(result));
          break;
        case "cancel":
          String transactionId = ChannelArgs.of(call.arguments).requireString("transactionId");
          session().cancel(transactionId, replyWith(result));
          break;
        case "getStatus":
          result.success(session().getStatus());
          break;
        case "dispose":
          session().dispose();
          result.success(null);
          break;
        default:
          result.notImplemented();
      }
    } catch (PosException e) {
      result.error(e.getCode().name(), e.getMessage(), null);
    }
  }

  private void initialize(MethodCall call, Result result) throws PosException {
    ChannelArgs args = ChannelArgs.of(call.arguments);
    GatewayType type = GatewayType.fromWireName(args.requireString("gateway"));
    String terminalId = args.requireString("terminalId").trim();
    long timeoutMs = args.optionalLong("timeoutMs", TerminalSession.DEFAULT_TIMEOUT_MS);
    TerminalLanguage language =
        args.has("language")
            ? TerminalLanguage.fromCode(args.requireString("language"))
            : TerminalLanguage.DEFAULT;
    session()
        .initialize(
            type,
            terminalId,
            timeoutMs,
            language,
            new PaymentCallback<Void>() {
              @Override
              public void onSuccess(Void value) {
                result.success(null);
              }

              @Override
              public void onError(@NonNull PosException error) {
                result.error(error.getCode().name(), error.getMessage(), null);
              }
            });
  }

  private TerminalSession session() {
    if (session == null) {
      session = sessionFactory.create(this::sendEvent);
    }
    return session;
  }

  private void sendEvent(@NonNull PaymentEvent event) {
    if (eventSink != null) {
      eventSink.success(event.toMap());
    }
  }

  /** Replies to Dart with the map of a payment or cancellation result. */
  private static <T extends ChannelValue> PaymentCallback<T> replyWith(Result result) {
    return new PaymentCallback<T>() {
      @Override
      public void onSuccess(T value) {
        result.success(value.toMap());
      }

      @Override
      public void onError(@NonNull PosException error) {
        result.error(error.getCode().name(), error.getMessage(), null);
      }
    };
  }
}
