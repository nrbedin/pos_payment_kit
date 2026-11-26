import 'package:flutter_test/flutter_test.dart';
import 'package:pos_payment_kit/pos_payment_kit.dart';
import 'package:pos_payment_kit/src/mappers/payment_request_mapper.dart';

void main() {
  test('toMap sends every field with the channel names', () {
    final request = PaymentRequest(
      amountInCents: 2590,
      method: PaymentMethod.credit,
      installments: 3,
      orderId: 'order-42',
    );

    expect(PaymentRequestMapper.toMap(request), {
      'amountInCents': 2590,
      'method': 'credit',
      'installments': 3,
      'orderId': 'order-42',
    });
  });
}
