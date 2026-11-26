import 'domain/cancellation_result.dart';
import 'domain/gateway_type.dart';
import 'domain/payment_event.dart';
import 'domain/payment_request.dart';
import 'domain/payment_result.dart';
import 'domain/pos_payment_exception.dart';
import 'domain/terminal_status.dart';
import 'platform/pos_payment_kit_platform.dart';

/// One payment API for Android POS terminals.
///
/// The app talks only to this class. The gateway picked in [initialize]
/// runs on the native side, and the app never knows which SDK is in use.
///
/// Commands that fail before they get a result throw a
/// [PosPaymentException]. Payment outcomes, including a declined card, come
/// as a [PaymentResult].
class PosPaymentKit {
  /// Creates the API. [platform] replaces the native side, for tests; by
  /// default it is [PosPaymentKitPlatform.instance].
  PosPaymentKit({PosPaymentKitPlatform? platform}) : _platform = platform;

  final PosPaymentKitPlatform? _platform;

  PosPaymentKitPlatform get _native =>
      _platform ?? PosPaymentKitPlatform.instance;

  /// Starts [gateway] for the terminal [terminalId].
  ///
  /// Call [dispose] before starting another gateway.
  Future<void> initialize({
    required GatewayType gateway,
    required String terminalId,
  }) async {
    final id = terminalId.trim();
    if (id.isEmpty) {
      throw ArgumentError.value(terminalId, 'terminalId', 'must not be empty');
    }
    await _native.initialize(gateway: gateway, terminalId: id);
  }

  /// Runs a payment and waits for its outcome. Only one payment runs at a
  /// time; a second call throws `GATEWAY_BUSY`.
  ///
  /// Listen to [events] to show the terminal messages while it runs.
  Future<PaymentResult> pay(PaymentRequest request) => _native.pay(request);

  /// Cancels (voids) the approved payment [transactionId].
  Future<CancellationResult> cancel(String transactionId) async {
    if (transactionId.trim().isEmpty) {
      throw ArgumentError.value(
          transactionId, 'transactionId', 'must not be empty');
    }
    return _native.cancel(transactionId);
  }

  /// Returns the current state of the native side.
  Future<TerminalStatus> getStatus() => _native.getStatus();

  /// Messages from the terminal while a payment runs. It is a broadcast
  /// stream, so more than one widget can listen to it.
  Stream<PaymentEvent> get events => _native.events;

  /// Stops the gateway and releases its resources.
  Future<void> dispose() => _native.dispose();
}
