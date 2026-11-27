import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos_payment_kit/pos_payment_kit.dart';

import 'app_harness.dart';

void main() {
  testWidgets('approved card payment, then a Pix payment', (tester) async {
    final app = AppHarness(tester);
    await app.start();

    // Magic amount shortcut: approved, R$ 25,90.
    await tester.tap(find.byKey(const Key('magic-90')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('charge')));
    await tester.pump();
    await tester.pump();

    // Live terminal messages, and no way back.
    expect(find.text('Insira ou aproxime o cartão'), findsOneWidget);
    expect(find.byKey(const Key('processing-hint')), findsOneWidget);
    expect(app.canPop, isFalse);

    await tester.pump(AppHarness.step);
    await tester.pump();
    expect(find.text('Digite a senha'), findsOneWidget);
    expect(find.text('Cartão lido (Chip)'), findsOneWidget);

    await app.finishPayment();

    expect(find.byKey(const Key('receipt')), findsOneWidget);
    expect(find.text('Pagamento aprovado'), findsOneWidget);
    expect(find.text(r'R$ 25,90'), findsOneWidget);
    expect(find.text('Elo'), findsOneWidget);
    expect(find.text('**** **** **** 5100'), findsOneWidget);
    expect(find.text('NP-00000001'), findsOneWidget);
    expect(app.canPop, isTrue);

    final sent = app.platform.payRequests.single;
    expect(sent.amountInCents, 2590);
    expect(sent.method, PaymentMethod.credit);
    expect(app.platform.initializeCalls.single.gateway, GatewayType.novaPay);

    // A Pix payment: no card data on the receipt, and the terminal is not
    // started again.
    await app.backToForm();
    await app.charge('12,00', method: 'pix');
    expect(find.text('Leia o QR Code no terminal'), findsOneWidget);
    await app.finishPayment();

    expect(find.byKey(const Key('receipt')), findsOneWidget);
    expect(find.text('Cartão'), findsNothing);
    expect(app.platform.payRequests.last.method, PaymentMethod.pix);
    expect(app.platform.initializeCalls, hasLength(1));
  });
}
