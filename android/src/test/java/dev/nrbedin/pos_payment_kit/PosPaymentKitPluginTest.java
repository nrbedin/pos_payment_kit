package dev.nrbedin.pos_payment_kit;

import static org.junit.Assert.assertEquals;
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.ArgumentMatchers.isNull;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.verify;

import dev.nrbedin.pos_payment_kit.core.TerminalLanguage;
import dev.nrbedin.pos_payment_kit.core.GatewayFactory;
import dev.nrbedin.pos_payment_kit.core.GatewayType;
import dev.nrbedin.pos_payment_kit.core.PaymentEvent;
import dev.nrbedin.pos_payment_kit.core.PaymentResult;
import dev.nrbedin.pos_payment_kit.core.TerminalSession;
import dev.nrbedin.pos_payment_kit.support.FakeAdapter;
import dev.nrbedin.pos_payment_kit.support.FakeScheduler;
import io.flutter.plugin.common.EventChannel;
import io.flutter.plugin.common.MethodCall;
import io.flutter.plugin.common.MethodChannel;
import java.util.EnumMap;
import java.util.HashMap;
import java.util.Map;
import org.junit.Before;
import org.junit.Test;
import org.mockito.ArgumentCaptor;

/** Method calls as Dart sends them, with a fake adapter behind the session. */
public class PosPaymentKitPluginTest {
  private FakeAdapter adapter;
  private FakeScheduler scheduler;
  private PosPaymentKitPlugin plugin;

  @Before
  public void setUp() {
    adapter = new FakeAdapter();
    scheduler = new FakeScheduler();
    Map<GatewayType, GatewayFactory.Provider> providers = new EnumMap<>(GatewayType.class);
    providers.put(GatewayType.SIM_PAY, () -> adapter);
    plugin =
        new PosPaymentKitPlugin(
            events -> new TerminalSession(new GatewayFactory(providers), scheduler, events));
  }

  private MethodChannel.Result call(String method, Object arguments) {
    MethodChannel.Result result = mock(MethodChannel.Result.class);
    plugin.onMethodCall(new MethodCall(method, arguments), result);
    return result;
  }

  private void initialize() {
    Map<String, Object> args = new HashMap<>();
    args.put("gateway", "simPay");
    args.put("terminalId", " T-01 ");
    args.put("timeoutMs", 1000);
    verify(call("initialize", args)).success(null);
  }

  private static Map<String, Object> payArgs() {
    Map<String, Object> args = new HashMap<>();
    args.put("amountInCents", 1000);
    args.put("method", "debit");
    args.put("installments", 1);
    args.put("orderId", "order-1");
    return args;
  }

  @SuppressWarnings("unchecked")
  private static Map<String, Object> successMap(MethodChannel.Result result) {
    ArgumentCaptor<Object> captor = ArgumentCaptor.forClass(Object.class);
    verify(result).success(captor.capture());
    return (Map<String, Object>) captor.getValue();
  }

  @Test
  public void usesTheDocumentedChannelNames() {
    assertEquals("dev.nrbedin/pos_payment_kit", PosPaymentKitPlugin.METHOD_CHANNEL);
    assertEquals("dev.nrbedin/pos_payment_kit/events", PosPaymentKitPlugin.EVENT_CHANNEL);
  }

  @Test
  public void initialize_trimsTheTerminalIdAndReportsStatus() {
    initialize();

    assertEquals("T-01", adapter.terminalId);
    Map<String, Object> status = successMap(call("getStatus", null));
    assertEquals(true, status.get("initialized"));
    assertEquals("simPay", status.get("gateway"));
  }

  @Test
  public void initialize_readsTheLanguage_andDefaultsToPortuguese() {
    initialize();
    assertEquals(TerminalLanguage.PT_BR, adapter.language);

    Map<String, Object> args = new HashMap<>();
    args.put("gateway", "simPay");
    args.put("terminalId", "T-01");
    args.put("language", "en");
    verify(call("initialize", args)).success(null);
    assertEquals(TerminalLanguage.EN, adapter.language);
  }

  @Test
  public void initialize_withAnUnknownLanguage_repliesInvalidArgument() {
    Map<String, Object> args = new HashMap<>();
    args.put("gateway", "simPay");
    args.put("terminalId", "T-01");
    args.put("language", "fr");

    verify(call("initialize", args)).error(eq("INVALID_ARGUMENT"), anyString(), isNull());
  }

  @Test
  public void initialize_withAnUnknownGateway_repliesWithAnError() {
    Map<String, Object> args = new HashMap<>();
    args.put("gateway", "other");
    args.put("terminalId", "T-01");

    verify(call("initialize", args)).error(eq("UNKNOWN_GATEWAY"), anyString(), isNull());
  }

  @Test
  public void initialize_withoutATerminalId_repliesInvalidArgument() {
    Map<String, Object> args = new HashMap<>();
    args.put("gateway", "simPay");

    verify(call("initialize", args)).error(eq("INVALID_ARGUMENT"), anyString(), isNull());
  }

  @Test
  public void pay_repliesWithTheResultMap() {
    initialize();
    MethodChannel.Result result = call("pay", payArgs());

    adapter.payCallback.onSuccess(
        PaymentResult.approved("tx-1", "A1", "Visa", "**** **** **** 1234"));

    Map<String, Object> map = successMap(result);
    assertEquals("approved", map.get("status"));
    assertEquals("tx-1", map.get("transactionId"));
  }

  @Test
  public void pay_beforeInitialize_repliesNotInitialized() {
    verify(call("pay", payArgs())).error(eq("NOT_INITIALIZED"), anyString(), isNull());
  }

  @Test
  public void pay_timesOutWithTheTimeoutFromInitialize() {
    initialize();
    MethodChannel.Result result = call("pay", payArgs());

    scheduler.advanceBy(1000);

    assertEquals("timedOut", successMap(result).get("status"));
  }

  @Test
  public void cancel_withoutATransactionId_repliesInvalidArgument() {
    initialize();

    verify(call("cancel", new HashMap<>())).error(eq("INVALID_ARGUMENT"), anyString(), isNull());
  }

  @Test
  public void events_goToTheListener() {
    EventChannel.EventSink sink = mock(EventChannel.EventSink.class);
    plugin.onListen(null, sink);
    initialize();
    call("pay", payArgs());

    adapter.events.emit(PaymentEvent.display("order-1", "Enter the PIN"));

    @SuppressWarnings("unchecked")
    ArgumentCaptor<Map<String, Object>> captor = ArgumentCaptor.forClass(Map.class);
    verify(sink).success(captor.capture());
    assertEquals("display", captor.getValue().get("type"));
    assertEquals("Enter the PIN", captor.getValue().get("message"));
  }

  @Test
  public void dispose_repliesAndUnknownMethodsAreNotImplemented() {
    initialize();

    verify(call("dispose", null)).success(null);
    verify(call("getPlatformVersion", null)).notImplemented();
  }
}
