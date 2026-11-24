import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:pos_payment_kit/pos_payment_kit.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('getPlatformVersion returns a value', (tester) async {
    final version = await PosPaymentKit().getPlatformVersion();

    // The value depends on the device, so only check that it is not empty.
    expect(version?.isNotEmpty, true);
  });
}
