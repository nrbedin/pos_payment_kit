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
  final initializeCalls = <({
    GatewayType gateway,
    String terminalId,
    TerminalLanguage language,
  })>[];

  /// Every request sent to `pay`.
  final payRequests = <PaymentRequest>[];

  /// Thrown by the next `initialize` calls, when set.
  PosPaymentException? initializeError;

  /// Thrown by the next `pay` calls, when set.
  PosPaymentException? payError;

  var _approved = 0;

  String _approve() {
    final id = 'NP-${(++_approved).toString().padLeft(8, '0')}';
    _approvedIds.add(id);
    return id;
  }

  Future<void> close() => _events.close();

  @override
  Future<void> initialize({
    required GatewayType gateway,
    required String terminalId,
    required Duration paymentTimeout,
    required TerminalLanguage language,
  }) async {
    initializeCalls
        .add((gateway: gateway, terminalId: terminalId, language: language));
    final error = initializeError;
    if (error != null) throw error;
    _initialized = true;
  }

  /// Number of `dispose` calls.
  var disposeCalls = 0;

  var _initialized = false;

  /// Operations (payments or cancellations) running now.
  var _running = 0;

  Future<T> _track<T>(Future<T> Function() operation) async {
    _running++;
    try {
      return await operation();
    } finally {
      _running--;
    }
  }

  @override
  Future<PaymentResult> pay(PaymentRequest request) =>
      _track(() => _pay(request));

  Future<PaymentResult> _pay(PaymentRequest request) async {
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
    // Like the NovaPay terminal, the texts follow the language of the last
    // initialize.
    final english = initializeCalls.isNotEmpty &&
        initializeCalls.last.language == TerminalLanguage.english;
    _events.add(PaymentDisplayMessage(
      message: switch ((isPix, english)) {
        (true, false) => 'Leia o QR Code no terminal',
        (true, true) => 'Scan the QR code on the terminal',
        (false, false) => 'Insira ou aproxime o cartão',
        (false, true) => 'Insert or tap the card',
      },
      timestamp: DateTime.now(),
      orderId: orderId,
    ));
    if (!isPix) {
      await step((now) =>
          PaymentCardRead(message: 'Chip', timestamp: now, orderId: orderId));
      _events.add(PaymentDisplayMessage(
        message: english ? 'Enter the PIN' : 'Digite a senha',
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
          transactionId: _approve(),
          authorizationCode: 'N12345',
          cardBrand: isPix ? null : 'Elo',
          maskedPan: isPix ? null : '**** **** **** 5100',
        ),
    };
  }

  /// Every transaction id sent to `cancel`.
  final cancelRequests = <String>[];

  /// Thrown by the next `cancel` calls, when set.
  PosPaymentException? cancelError;

  final _approvedIds = <String>{};
  final _cancelledIds = <String>{};

  /// Like the real adapters: only approved, not yet cancelled ids of this
  /// session can be cancelled. Answers after one [stepDelay].
  @override
  Future<CancellationResult> cancel(String transactionId) =>
      _track(() => _cancel(transactionId));

  Future<CancellationResult> _cancel(String transactionId) async {
    cancelRequests.add(transactionId);
    final error = cancelError;
    if (error != null) throw error;
    await Future<void>.delayed(stepDelay);
    if (!_approvedIds.contains(transactionId)) {
      return const CancellationRejected(
          errorCode: PosErrorCode.transactionNotFound);
    }
    if (!_cancelledIds.add(transactionId)) {
      return const CancellationRejected(
          errorCode: PosErrorCode.alreadyCancelled);
    }
    return const CancellationSucceeded(message: 'Transaction cancelled');
  }

  @override
  Future<TerminalStatus> getStatus() async => TerminalStatus(
        initialized: _initialized,
        busy: _running > 0,
        gateway: _initialized ? initializeCalls.last.gateway : null,
      );

  @override
  Stream<PaymentEvent> get events => _events.stream;

  @override
  Future<void> dispose() async {
    disposeCalls++;
    _initialized = false;
  }
}
