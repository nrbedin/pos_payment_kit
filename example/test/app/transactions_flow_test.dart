import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'app_harness.dart';

void main() {
  testWidgets('history, detail and cancellation', (tester) async {
    final app = AppHarness(tester);
    await app.start();

    // Empty history at first.
    await tester.tap(find.byKey(const Key('open-history')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('history-empty')), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    // Two approved payments and one declined.
    await app.charge('25.90');
    await app.finishPayment();
    await app.backToForm();
    await app.charge('25.05', method: 'debit');
    await app.finishPayment();
    await app.backToForm();
    await app.charge('12', method: 'pix');
    await app.finishPayment();
    await app.backToForm();

    // The history shows only the approved ones, newest first.
    await tester.tap(find.byKey(const Key('open-history')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('history-list')), findsOneWidget);
    final tiles = find.descendant(
      of: find.byKey(const Key('history-list')),
      matching: find.byType(ListTile),
    );
    expect(tiles, findsNWidgets(2));
    expect(
      find.descendant(of: tiles.first, matching: find.text(r'R$ 12.00')),
      findsOneWidget,
    );

    // Detail of the card payment.
    await tester.tap(find.byKey(const Key('transaction-NP-00000001')));
    await tester.pumpAndSettle();
    expect(find.text('**** **** **** 5100'), findsOneWidget);
    expect(find.text('NovaPay'), findsOneWidget);
    expect(
      find.descendant(
          of: find.byKey(const Key('status')), matching: find.text('Approved')),
      findsOneWidget,
    );

    // "Keep it" closes the dialog without cancelling.
    await tester.tap(find.byKey(const Key('cancel-transaction')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Keep it'));
    await tester.pumpAndSettle();
    expect(app.platform.cancelRequests, isEmpty);

    // Confirm: in progress (no way back), then cancelled.
    await tester.tap(find.byKey(const Key('cancel-transaction')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirm-cancel')));
    await tester.pump();
    await tester.pump();
    expect(find.byKey(const Key('cancelling')), findsOneWidget);
    expect(
      tester.widget<PopScope<Object?>>(find.byType(PopScope).last).canPop,
      isFalse,
    );

    await tester.pump(AppHarness.step);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('cancel-done')), findsOneWidget);
    expect(
      find.descendant(
          of: find.byKey(const Key('status')),
          matching: find.text('Cancelled')),
      findsOneWidget,
    );
    expect(find.byKey(const Key('cancel-transaction')), findsNothing);
    expect(app.platform.cancelRequests, ['NP-00000001']);

    // The list shows the new status.
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byKey(const Key('transaction-NP-00000001')),
        matching: find.text('Cancelled'),
      ),
      findsOneWidget,
    );
  });
}
