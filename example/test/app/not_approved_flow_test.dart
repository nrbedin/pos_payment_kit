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
    expect(find.text('Informe um valor maior que zero.'), findsOneWidget);
    expect(app.platform.payRequests, isEmpty);

    // ,05: declined, then "Try again" sends the same amount, new order id.
    await app.charge('25,05', method: 'debit');
    await app.finishPayment();
    expect(find.byKey(const Key('not-approved')), findsOneWidget);
    expect(find.text('Saldo insuficiente'), findsOneWidget);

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
    await app.charge('25,13');
    await app.finishPayment();
    expect(find.text('O terminal não respondeu'), findsOneWidget);

    // ,66: terminal error.
    await app.backToForm();
    await app.charge('25,66');
    await app.finishPayment();
    expect(find.text('Erro no terminal'), findsOneWidget);

    // ,77: cancelled by the customer.
    await app.backToForm();
    await app.charge('25,77');
    await app.finishPayment();
    expect(find.text('Cancelado no terminal'), findsOneWidget);
  });
}
