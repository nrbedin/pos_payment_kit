import 'package:flutter_test/flutter_test.dart';
import 'package:pos_checkout_demo/main.dart';

void main() {
  testWidgets('shows the app title', (tester) async {
    await tester.pumpWidget(const DemoApp());

    expect(find.text('POS Checkout Demo'), findsOneWidget);
  });
}
