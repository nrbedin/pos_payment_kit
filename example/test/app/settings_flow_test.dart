import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos_checkout_demo/app/core/data/terminal_settings_storage.dart';
import 'package:pos_payment_kit/pos_payment_kit.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_harness.dart';

void main() {
  testWidgets('switch the gateway, then pay and see it in the history',
      (tester) async {
    final app = AppHarness(tester);
    await app.start();

    // The terminal starts on the first payment, so it is not running yet.
    await tester.tap(find.byKey(const Key('open-settings')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Not started'), findsOneWidget);
    expect(
      tester
          .widget<TextField>(find.byKey(const Key('terminal-id')))
          .controller!
          .text,
      'AURORA-01',
    );

    // Switch to SimPay on another terminal.
    await tester.tap(find.byKey(const Key('gateway-simPay')));
    await tester.pump();
    await tester.enterText(find.byKey(const Key('terminal-id')), 'cafe-02');
    await tester.tap(find.byKey(const Key('apply')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('applied')), findsOneWidget);
    expect(find.text('SimPay is ready on CAFE-02.'), findsOneWidget);
    expect(find.text('SimPay · ready'), findsOneWidget);
    expect(app.platform.initializeCalls.single.gateway, GatewayType.simPay);
    expect(app.platform.initializeCalls.single.terminalId, 'CAFE-02');
    expect(app.platform.disposeCalls, 1);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(TerminalSettingsStorage.storageKey),
        contains('"gateway":"simPay"'));

    // An invalid id is refused and does not touch the terminal.
    await tester.enterText(find.byKey(const Key('terminal-id')), 'x');
    await tester.tap(find.byKey(const Key('apply')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('apply-failed')), findsOneWidget);
    expect(app.platform.initializeCalls, hasLength(1));

    // Back to the checkout: the payment uses the running terminal.
    await tester.pageBack();
    await tester.pumpAndSettle();
    await app.charge('25.90');
    await app.finishPayment();
    expect(find.byKey(const Key('receipt')), findsOneWidget);
    expect(app.platform.initializeCalls, hasLength(1));

    // The history records the gateway that approved it.
    await app.backToForm();
    await tester.tap(find.byKey(const Key('open-history')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('transaction-NP-00000001')));
    await tester.pumpAndSettle();
    expect(find.text('SimPay'), findsOneWidget);
  });
}
