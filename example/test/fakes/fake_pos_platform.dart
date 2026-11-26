import 'dart:async';

import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:pos_payment_kit/pos_payment_kit.dart';
import 'package:pos_payment_kit/pos_payment_kit_platform_interface.dart';

/// Native side for tests. A payment sends the same kind of messages as the
/// NovaPay gateway, one every [stepDelay], and its outcome follows the magic
/// amounts. Works with `fake_async` and with `WidgetTester.pump`.
class FakePosPlatform extends PosPaymentKitPlatform
    with MockPlatformInterfaceMixin {
  FakePosPlatform({this.stepDelay = const Duration(milliseconds: 500)});

  /// Time between two terminal messages.
  final Duration stepDelay;

  final _events = StreamController<PaymentEvent>.broadcast();

  /// Arguments of every `initialize` call.
  final initializeCalls = <({GatewayType gateway, String terminalId})>[];

  /// Every request sent to `pay`.
  final payRequests = <PaymentRequest>[];

  /// Thrown by the next `initialize` calls, when set.
  PosPaymentException? initializeError;

  /// Thrown by the next `pay` calls, when set.
  PosPaymentException? payError;

  var _approved = 0;

  Future<void> close() => _events.close();

  @override
  Future<void> initialize({
    required GatewayType gateway,
    required String terminalId,
    required Duration paymentTimeout,
  }) async {
    initializeCalls.add((gateway: gateway, terminalId: terminalId));
    final error = initializeError;
    if (error != null) throw error;
  }

  @override
  Future<PaymentResult> pay(PaymentRequest request) async {
    payRequests.add(request);
    final error = payError;
    if (error != null) throw error;

    final orderId = request.orderId;
    Future<void> step(PaymentEvent Function(DateTime now) event) async {
      await Future<void>.delayed(stepDelay);
      _events.add(event(DateTime.now()));
    }

    final cents = request.amountInCents % 100;
    final isPix = request.method == PaymentMethod.pix;
    _events.add(PaymentDisplayMessage(
      message: isPix ? 'Scan the QR code' : 'Insert or tap the card',
      timestamp: DateTime.now(),
      orderId: orderId,
    ));
    if (!isPix) {
      await step((now) =>
          PaymentCardRead(message: 'Chip', timestamp: now, orderId: orderId));
      _events.add(PaymentDisplayMessage(
        message: 'Enter the PIN',
        timestamp: DateTime.now(),
        orderId: orderId,
      ));
    }
    if (cents == 66) {
      await step((now) => PaymentFinished(timestamp: now, orderId: orderId));
      return const PaymentFailed(
          errorCode: PosErrorCode.terminalError, message: 'Chip error');
    }
    if (cents == 77) {
      await step((now) => PaymentFinished(timestamp: now, orderId: orderId));
      return const PaymentCancelled(message: 'Cancel key pressed');
    }
    await step(
        (now) => PaymentProcessingStarted(timestamp: now, orderId: orderId));
    await step((now) => PaymentFinished(timestamp: now, orderId: orderId));
    return switch (cents) {
      5 => const PaymentDeclined(
          errorCode: PosErrorCode.insufficientFunds,
          message: 'Insufficient funds',
        ),
      13 => const PaymentTimedOut(message: 'The terminal did not answer'),
      _ => PaymentApproved(
          transactionId: 'NP-${(++_approved).toString().padLeft(8, '0')}',
          authorizationCode: 'N12345',
          cardBrand: isPix ? null : 'Elo',
          maskedPan: isPix ? null : '**** **** **** 5100',
        ),
    };
  }

  @override
  Future<CancellationResult> cancel(String transactionId) async =>
      const CancellationSucceeded();

  @override
  Future<TerminalStatus> getStatus() async => TerminalStatus(
        initialized: initializeCalls.isNotEmpty,
        busy: false,
        gateway: initializeCalls.isEmpty ? null : initializeCalls.last.gateway,
      );

  @override
  Stream<PaymentEvent> get events => _events.stream;

  @override
  Future<void> dispose() async {}
}
