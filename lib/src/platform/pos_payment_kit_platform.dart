import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import '../domain/cancellation_result.dart';
import '../domain/gateway_type.dart';
import '../domain/payment_event.dart';
import '../domain/payment_request.dart';
import '../domain/payment_result.dart';
import '../domain/terminal_language.dart';
import '../domain/terminal_status.dart';
import 'method_channel_pos_payment_kit.dart';

/// Platform side of the plugin.
///
/// The default is [MethodChannelPosPaymentKit]. Tests can set [instance] to
/// a fake that uses `MockPlatformInterfaceMixin`.
abstract class PosPaymentKitPlatform extends PlatformInterface {
  /// Creates a platform. Subclasses must call this constructor.
  PosPaymentKitPlatform() : super(token: _token);

  static final Object _token = Object();

  static PosPaymentKitPlatform _instance = MethodChannelPosPaymentKit();

  /// Platform in use. Defaults to [MethodChannelPosPaymentKit].
  static PosPaymentKitPlatform get instance => _instance;

  /// Replaces the platform in use. The token check makes sure [instance]
  /// extends this class instead of only implementing it.
  static set instance(PosPaymentKitPlatform instance) {
    PlatformInterface.verifyToken(instance, _token);
    _instance = instance;
  }

  /// Starts [gateway] for the terminal [terminalId]. Each payment or
  /// cancellation ends with a timeout after [paymentTimeout]. The terminal
  /// shows its texts in [language].
  Future<void> initialize({
    required GatewayType gateway,
    required String terminalId,
    required Duration paymentTimeout,
    required TerminalLanguage language,
  }) {
    throw UnimplementedError('initialize() has not been implemented.');
  }

  /// Runs a payment and waits for its outcome.
  Future<PaymentResult> pay(PaymentRequest request) {
    throw UnimplementedError('pay() has not been implemented.');
  }

  /// Cancels (voids) the approved payment [transactionId].
  Future<CancellationResult> cancel(String transactionId) {
    throw UnimplementedError('cancel() has not been implemented.');
  }

  /// Returns the current state of the native side.
  Future<TerminalStatus> getStatus() {
    throw UnimplementedError('getStatus() has not been implemented.');
  }

  /// Messages from the terminal while a payment runs.
  Stream<PaymentEvent> get events {
    throw UnimplementedError('events has not been implemented.');
  }

  /// Stops the gateway and releases its resources.
  Future<void> dispose() {
    throw UnimplementedError('dispose() has not been implemented.');
  }
}
