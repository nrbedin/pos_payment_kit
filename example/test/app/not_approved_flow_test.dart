import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'app_harness.dart';

void main() {
  testWidgets('invalid amount, declined with retry, timeout, error, cancel',
      (tester) async {
    final app = AppHarness(tester);
    await app.start();

    // Invalid amount: error on the field, nothing sent.
    await tester.tap(find.byKey(const Key('charge')));
    await tester.pump();
    expect(find.text('Enter an amount above zero.'), findsOneWidget);
    expect(app.platform.payRequests, isEmpty);

    // ,05: declined, then "Try again" sends the same amount, new order id.
    await app.charge('25.05', method: 'debit');
    await app.finishPayment();
    expect(find.byKey(const Key('not-approved')), findsOneWidget);
    expect(find.text('Insufficient funds'), findsOneWidget);

    await tester.tap(find.byKey(const Key('retry')));
    await tester.pump();
    await app.finishPayment();
    expect(find.byKey(const Key('not-approved')), findsOneWidget);
    final requests = app.platform.payRequests;
    expect(requests, hasLength(2));
    expect(requests.last.amountInCents, 2505);
    expect(requests.last.orderId, isNot(requests.first.orderId));

    // ,13: timeout.
    await app.backToForm();
    await app.charge('25.13');
    await app.finishPayment();
    expect(find.text('The terminal did not answer'), findsOneWidget);

    // ,66: terminal error, with the terminal's own text.
    await app.backToForm();
    await app.charge('25.66');
    await app.finishPayment();
    expect(find.text('Terminal error'), findsOneWidget);
    expect(find.text('Terminal: Chip error'), findsOneWidget);

    // ,77: cancelled by the customer.
    await app.backToForm();
    await app.charge('25.77');
    await app.finishPayment();
    expect(find.text('Cancelled on the terminal'), findsOneWidget);
  });
}
