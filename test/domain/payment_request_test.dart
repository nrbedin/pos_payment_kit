import 'package:flutter_test/flutter_test.dart';
import 'package:pos_payment_kit/pos_payment_kit.dart';

void main() {
  PaymentRequest request({
    int amountInCents = 1000,
    PaymentMethod method = PaymentMethod.credit,
    int installments = 1,
    String orderId = 'order-1',
  }) =>
      PaymentRequest(
        amountInCents: amountInCents,
        method: method,
        installments: installments,
        orderId: orderId,
      );

  test('creates a valid request with one installment by default', () {
    final result = PaymentRequest(
      amountInCents: 1050,
      method: PaymentMethod.debit,
      orderId: 'order-1',
    );

    expect(result.amountInCents, 1050);
    expect(result.method, PaymentMethod.debit);
    expect(result.installments, 1);
    expect(result.orderId, 'order-1');
  });

  test('accepts up to 12 installments on credit', () {
    expect(request(installments: 12).installments, 12);
  });

  group('throws ArgumentError when', () {
    test('the amount is zero or negative', () {
      expect(() => request(amountInCents: 0), throwsArgumentError);
      expect(() => request(amountInCents: -1), throwsArgumentError);
    });

    test('installments are out of range', () {
      expect(() => request(installments: 0), throwsArgumentError);
      expect(() => request(installments: 13), throwsArgumentError);
    });

    test('a method other than credit has installments', () {
      for (final method in [
        PaymentMethod.debit,
        PaymentMethod.voucher,
        PaymentMethod.pix,
      ]) {
        expect(
          () => request(method: method, installments: 2),
          throwsArgumentError,
          reason: method.name,
        );
      }
    });

    test('the order id is blank', () {
      expect(() => request(orderId: ''), throwsArgumentError);
      expect(() => request(orderId: '   '), throwsArgumentError);
    });
  });
}
