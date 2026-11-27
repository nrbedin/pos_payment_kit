import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos_payment_kit/pos_payment_kit.dart';
import 'package:pos_payment_kit/pos_payment_kit_platform_interface.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  late MethodChannelPosPaymentKit platform;
  late List<MethodCall> calls;

  /// Makes the native side answer every call with [handler].
  void answer(Object? Function(MethodCall call) handler) {
    messenger.setMockMethodCallHandler(
      MethodChannelPosPaymentKit.methodChannel,
      (call) async {
        calls.add(call);
        return handler(call);
      },
    );
  }

  Matcher throwsPosError(PosErrorCode code) => throwsA(
        isA<PosPaymentException>().having((e) => e.code, 'code', code),
      );

  setUp(() {
    platform = MethodChannelPosPaymentKit();
    calls = [];
  });

  tearDown(() {
    messenger.setMockMethodCallHandler(
        MethodChannelPosPaymentKit.methodChannel, null);
    messenger.setMockStreamHandler(
        MethodChannelPosPaymentKit.eventChannel, null);
  });

  test('uses the documented channel names', () {
    expect(MethodChannelPosPaymentKit.methodChannel.name,
        'dev.nrbedin/pos_payment_kit');
    expect(MethodChannelPosPaymentKit.eventChannel.name,
        'dev.nrbedin/pos_payment_kit/events');
  });

  test('initialize sends the gateway, terminal id, timeout and language',
      () async {
    answer((_) => null);

    await platform.initialize(
      gateway: GatewayType.novaPay,
      terminalId: 'T-01',
      paymentTimeout: const Duration(seconds: 20),
      language: TerminalLanguage.english,
    );

    expect(calls.single.method, 'initialize');
    expect(calls.single.arguments, {
      'gateway': 'novaPay',
      'terminalId': 'T-01',
      'timeoutMs': 20000,
      'language': 'en',
    });
  });

  test('pay sends the request and reads the result', () async {
    answer((_) => {
          'status': 'approved',
          'transactionId': 'tx-1',
          'authorizationCode': 'A1B2C3',
          'cardBrand': 'Visa',
          'maskedPan': '**** **** **** 1234',
        });

    final result = await platform.pay(PaymentRequest(
      amountInCents: 1000,
      method: PaymentMethod.credit,
      installments: 2,
      orderId: 'order-1',
    ));

    expect(calls.single.method, 'pay');
    expect(calls.single.arguments, {
      'amountInCents': 1000,
      'method': 'credit',
      'installments': 2,
      'orderId': 'order-1',
    });
    expect(result, isA<PaymentApproved>());
  });

  test('cancel sends the transaction id and reads the result', () async {
    answer((_) => {'status': 'rejected', 'errorCode': 'TRANSACTION_NOT_FOUND'});

    final result = await platform.cancel('tx-9');

    expect(calls.single.method, 'cancel');
    expect(calls.single.arguments, {'transactionId': 'tx-9'});
    expect(
      result,
      isA<CancellationRejected>().having(
          (r) => r.errorCode, 'errorCode', PosErrorCode.transactionNotFound),
    );
  });

  test('getStatus and dispose call the native side', () async {
    answer((call) => call.method == 'getStatus'
        ? {'initialized': true, 'gateway': 'simPay', 'busy': false}
        : null);

    final status = await platform.getStatus();
    await platform.dispose();

    expect(status.gateway, GatewayType.simPay);
    expect(calls.map((c) => c.method), ['getStatus', 'dispose']);
  });

  group('errors', () {
    test('a PlatformException becomes a PosPaymentException', () async {
      answer((_) => throw PlatformException(
            code: 'GATEWAY_BUSY',
            message: 'A payment is in progress',
          ));

      final future = platform.pay(PaymentRequest(
        amountInCents: 100,
        method: PaymentMethod.debit,
        orderId: 'order-1',
      ));

      await expectLater(
        future,
        throwsA(isA<PosPaymentException>()
            .having((e) => e.code, 'code', PosErrorCode.gatewayBusy)
            .having((e) => e.message, 'message', 'A payment is in progress')),
      );
    });

    test('an unknown native code becomes UNKNOWN and keeps the raw code',
        () async {
      answer((_) => throw PlatformException(code: 'PRINTER_JAM'));

      await expectLater(
        platform.dispose(),
        throwsA(isA<PosPaymentException>()
            .having((e) => e.code, 'code', PosErrorCode.unknown)
            .having((e) => e.rawCode, 'rawCode', 'PRINTER_JAM')),
      );
    });

    test('a missing or malformed response becomes INVALID_RESPONSE', () async {
      answer((_) => null);
      await expectLater(
          platform.getStatus(), throwsPosError(PosErrorCode.invalidResponse));

      answer((_) => 'not a map');
      await expectLater(platform.cancel('tx-1'),
          throwsPosError(PosErrorCode.invalidResponse));

      answer((_) => {'status': 'pending'});
      await expectLater(
        platform.pay(PaymentRequest(
          amountInCents: 100,
          method: PaymentMethod.pix,
          orderId: 'order-1',
        )),
        throwsPosError(PosErrorCode.invalidResponse),
      );
    });
  });

  group('events', () {
    test('maps events and errors from the event channel', () async {
      messenger.setMockStreamHandler(
        MethodChannelPosPaymentKit.eventChannel,
        MockStreamHandler.inline(onListen: (arguments, sink) {
          sink.success({
            'type': 'display',
            'message': 'Insert or tap the card',
            'orderId': 'order-1',
            'timestamp': 1764000000000,
          });
          sink.error(code: 'TERMINAL_ERROR', message: 'Reader failed');
          sink.success({'type': 'beep', 'timestamp': 1764000000000});
          sink.success({'type': 'finished', 'timestamp': 1764000000001});
          sink.endOfStream();
        }),
      );

      final events = <PaymentEvent>[];
      final errors = <Object>[];
      final done = Completer<void>();
      platform.events.listen(
        events.add,
        onError: errors.add,
        onDone: done.complete,
      );
      await done.future;

      expect(events, [
        isA<PaymentDisplayMessage>()
            .having((e) => e.message, 'message', 'Insert or tap the card')
            .having((e) => e.orderId, 'orderId', 'order-1'),
        isA<PaymentFinished>(),
      ]);
      expect(errors, [
        isA<PosPaymentException>()
            .having((e) => e.code, 'code', PosErrorCode.terminalError),
        isA<PosPaymentException>()
            .having((e) => e.code, 'code', PosErrorCode.invalidResponse),
      ]);
    });

    test('returns the same broadcast stream every time', () {
      expect(platform.events, same(platform.events));
      expect(platform.events.isBroadcast, isTrue);
    });
  });
}
