import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos_payment_kit/pos_payment_kit.dart';

import 'app_harness.dart';

void main() {
  testWidgets('a busy terminal shows a failure, and retry works',
      (tester) async {
    final app = AppHarness(tester);
    await app.start();
    app.platform.payError = const PosPaymentException(PosErrorCode.gatewayBusy);

    await app.charge('10');
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('failed')), findsOneWidget);
    expect(find.textContaining('ocupado'), findsOneWidget);
    expect(app.canPop, isTrue);

    app.platform.payError = null;
    await tester.tap(find.byKey(const Key('retry')));
    await tester.pump();
    await app.finishPayment();

    expect(find.byKey(const Key('receipt')), findsOneWidget);
  });
}
