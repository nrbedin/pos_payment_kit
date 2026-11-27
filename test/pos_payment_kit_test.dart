import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:pos_payment_kit/pos_payment_kit.dart';
import 'package:pos_payment_kit/pos_payment_kit_platform_interface.dart';

/// Fake native side that records calls and returns canned answers.
class FakePlatform extends PosPaymentKitPlatform
    with MockPlatformInterfaceMixin {
  final calls = <String>[];
  final eventsController = StreamController<PaymentEvent>.broadcast();
  GatewayType? gateway;
  String? terminalId;
  Duration? paymentTimeout;
  TerminalLanguage? language;
  PaymentRequest? lastRequest;
  String? lastTransactionId;
  Object? error;

  PaymentResult payResult = const PaymentApproved(
    transactionId: 'tx-1',
    authorizationCode: 'A1B2C3',
  );

  Future<void> close() => eventsController.close();

  void _record(String call) {
    calls.add(call);
    final pending = error;
    if (pending != null) throw pending;
  }

  @override
  Future<void> initialize({
    required GatewayType gateway,
    required String terminalId,
    required Duration paymentTimeout,
    required TerminalLanguage language,
  }) async {
    _record('initialize');
    this.language = language;
    this.gateway = gateway;
    this.terminalId = terminalId;
    this.paymentTimeout = paymentTimeout;
  }

  @override
  Future<PaymentResult> pay(PaymentRequest request) async {
    _record('pay');
    lastRequest = request;
    return payResult;
  }

  @override
  Future<CancellationResult> cancel(String transactionId) async {
    _record('cancel');
    lastTransactionId = transactionId;
    return const CancellationSucceeded();
  }

  @override
  Future<TerminalStatus> getStatus() async {
    _record('getStatus');
    return TerminalStatus(
        initialized: gateway != null, busy: false, gateway: gateway);
  }

  @override
  Stream<PaymentEvent> get events => eventsController.stream;

  @override
  Future<void> dispose() async {
    _record('dispose');
    gateway = null;
  }
}

void main() {
  late FakePlatform fake;
  late PosPaymentKit kit;

  final request = PaymentRequest(
    amountInCents: 1000,
    method: PaymentMethod.debit,
    orderId: 'order-1',
  );

  setUp(() {
    fake = FakePlatform();
    kit = PosPaymentKit(platform: fake);
  });

  tearDown(() => fake.close());

  test('the default platform uses method channels', () {
    expect(PosPaymentKitPlatform.instance, isA<MethodChannelPosPaymentKit>());
  });

  test('uses PosPaymentKitPlatform.instance when no platform is given',
      () async {
    final previous = PosPaymentKitPlatform.instance;
    addTearDown(() => PosPaymentKitPlatform.instance = previous);
    PosPaymentKitPlatform.instance = fake;

    await PosPaymentKit().getStatus();

    expect(fake.calls, ['getStatus']);
  });

  test('initialize trims the terminal id and uses the default timeout',
      () async {
    await kit.initialize(gateway: GatewayType.simPay, terminalId: ' T-01 ');

    expect(fake.gateway, GatewayType.simPay);
    expect(fake.terminalId, 'T-01');
    expect(fake.paymentTimeout, PosPaymentKit.defaultPaymentTimeout);
    expect(fake.language, TerminalLanguage.portugueseBrazil);
  });

  test('initialize passes a custom timeout and language', () async {
    await kit.initialize(
      gateway: GatewayType.simPay,
      terminalId: 'T-01',
      paymentTimeout: const Duration(seconds: 5),
      language: TerminalLanguage.english,
    );

    expect(fake.paymentTimeout, const Duration(seconds: 5));
    expect(fake.language, TerminalLanguage.english);
  });

  test('initialize rejects bad arguments without calling the platform',
      () async {
    await expectLater(
      kit.initialize(gateway: GatewayType.simPay, terminalId: '  '),
      throwsArgumentError,
    );
    await expectLater(
      kit.initialize(
        gateway: GatewayType.simPay,
        terminalId: 'T-01',
        paymentTimeout: Duration.zero,
      ),
      throwsArgumentError,
    );
    expect(fake.calls, isEmpty);
  });

  test('pay passes the request and returns the platform result', () async {
    fake.payResult = const PaymentDeclined(
      errorCode: PosErrorCode.insufficientFunds,
    );

    final result = await kit.pay(request);

    expect(fake.lastRequest, same(request));
    expect(
      result,
      isA<PaymentDeclined>().having(
          (r) => r.errorCode, 'errorCode', PosErrorCode.insufficientFunds),
    );
  });

  test('cancel passes the transaction id and rejects a blank one', () async {
    expect(await kit.cancel('tx-1'), isA<CancellationSucceeded>());
    expect(fake.lastTransactionId, 'tx-1');

    await expectLater(kit.cancel(''), throwsArgumentError);
    expect(fake.calls, ['cancel']);
  });

  test('getStatus and dispose reach the platform', () async {
    await kit.initialize(gateway: GatewayType.novaPay, terminalId: 'T-01');
    expect((await kit.getStatus()).gateway, GatewayType.novaPay);

    await kit.dispose();

    expect((await kit.getStatus()).initialized, isFalse);
    expect(fake.calls, ['initialize', 'getStatus', 'dispose', 'getStatus']);
  });

  test('events come from the platform', () async {
    final event = PaymentDisplayMessage(
      message: 'Enter the PIN',
      timestamp: DateTime(2026),
    );

    final next = kit.events.first;
    fake.eventsController.add(event);

    expect(await next, same(event));
  });

  test('errors from the platform reach the caller', () async {
    fake.error = const PosPaymentException(PosErrorCode.notInitialized);

    await expectLater(
      kit.pay(request),
      throwsA(isA<PosPaymentException>()
          .having((e) => e.code, 'code', PosErrorCode.notInitialized)),
    );
  });
}
