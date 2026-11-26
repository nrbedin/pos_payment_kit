// End-to-end tests of the plugin with the real SimPay adapter (real threads
// and delays). They need a device or emulator:
//
//   cd example && fvm flutter test integration_test
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:pos_payment_kit/pos_payment_kit.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  final kit = PosPaymentKit();
  var order = 0;

  PaymentRequest request(int cents) => PaymentRequest(
        amountInCents: cents,
        method: PaymentMethod.credit,
        orderId: 'it-${++order}',
      );

  setUp(() => kit.initialize(
        gateway: GatewayType.simPay,
        terminalId: 'T-01',
        paymentTimeout: const Duration(seconds: 6),
      ));

  tearDown(kit.dispose);

  testWidgets('approves, sends events and cancels', (tester) async {
    final events = <PaymentEvent>[];
    final subscription = kit.events.listen(events.add);
    addTearDown(subscription.cancel);

    final result = await kit.pay(request(1000));

    expect(result, isA<PaymentApproved>());
    final approved = result as PaymentApproved;
    expect(approved.maskedPan, '**** **** **** 1111');
    expect(events.first, isA<PaymentProcessingStarted>());
    expect(events.last, isA<PaymentFinished>());

    expect(
        await kit.cancel(approved.transactionId), isA<CancellationSucceeded>());
  });

  testWidgets('maps the magic amounts', (tester) async {
    expect(await kit.pay(request(1005)), isA<PaymentDeclined>());
    expect(await kit.pay(request(1066)), isA<PaymentFailed>());
    expect(await kit.pay(request(1077)), isA<PaymentCancelled>());
  });

  testWidgets('times out a terminal that does not answer', (tester) async {
    expect(await kit.pay(request(1013)), isA<PaymentTimedOut>());

    // The aborted SDK is free again for the next payment.
    expect(await kit.pay(request(1000)), isA<PaymentApproved>());
  });

  testWidgets('rejects a second payment while one runs', (tester) async {
    final first = kit.pay(request(1000));

    await expectLater(
      kit.pay(request(2000)),
      throwsA(isA<PosPaymentException>()
          .having((e) => e.code, 'code', PosErrorCode.gatewayBusy)),
    );
    expect(await first, isA<PaymentApproved>());
  });

  testWidgets('reports the status', (tester) async {
    final status = await kit.getStatus();

    expect(status.initialized, isTrue);
    expect(status.gateway, GatewayType.simPay);
    expect(status.busy, isFalse);
  });
}
