import 'package:flutter_test/flutter_test.dart';
import 'package:pos_payment_kit/pos_payment_kit.dart';
import 'package:pos_payment_kit/src/mappers/payment_result_mapper.dart';

void main() {
  PaymentResult map(Map<Object?, Object?> value) =>
      PaymentResultMapper.fromMap(value);

  test('reads an approved card payment', () {
    final result = map({
      'status': 'approved',
      'transactionId': 'tx-1',
      'authorizationCode': 'A1B2C3',
      'cardBrand': 'Visa',
      'maskedPan': '**** **** **** 1234',
    });

    expect(
      result,
      isA<PaymentApproved>()
          .having((r) => r.transactionId, 'transactionId', 'tx-1')
          .having((r) => r.authorizationCode, 'authorizationCode', 'A1B2C3')
          .having((r) => r.cardBrand, 'cardBrand', 'Visa')
          .having((r) => r.maskedPan, 'maskedPan', '**** **** **** 1234'),
    );
  });

  test('reads an approved Pix payment without card data', () {
    final result = map({
      'status': 'approved',
      'transactionId': 'tx-2',
      'authorizationCode': 'PIX123',
    });

    expect(
      result,
      isA<PaymentApproved>()
          .having((r) => r.cardBrand, 'cardBrand', isNull)
          .having((r) => r.maskedPan, 'maskedPan', isNull),
    );
  });

  test('reads a declined payment with its error code', () {
    final result = map({
      'status': 'declined',
      'errorCode': 'INSUFFICIENT_FUNDS',
      'message': 'Insufficient funds',
    });

    expect(
      result,
      isA<PaymentDeclined>()
          .having(
              (r) => r.errorCode, 'errorCode', PosErrorCode.insufficientFunds)
          .having((r) => r.message, 'message', 'Insufficient funds'),
    );
  });

  test('uses DECLINED when a declined payment has no error code', () {
    expect(
      map({'status': 'declined'}),
      isA<PaymentDeclined>()
          .having((r) => r.errorCode, 'errorCode', PosErrorCode.declined),
    );
  });

  test('reads cancelled and timed out payments', () {
    expect(
      map({'status': 'cancelled', 'message': 'Cancelled by customer'}),
      isA<PaymentCancelled>()
          .having((r) => r.message, 'message', 'Cancelled by customer'),
    );
    expect(map({'status': 'timedOut'}), isA<PaymentTimedOut>());
  });

  test('reads a failed payment and keeps unknown codes as unknown', () {
    expect(
      map({'status': 'failed', 'errorCode': 'TERMINAL_ERROR'}),
      isA<PaymentFailed>()
          .having((r) => r.errorCode, 'errorCode', PosErrorCode.terminalError),
    );
    expect(
      map({'status': 'failed', 'errorCode': 'PAPER_JAM'}),
      isA<PaymentFailed>()
          .having((r) => r.errorCode, 'errorCode', PosErrorCode.unknown),
    );
  });

  group('throws FormatException when', () {
    test('the status is missing or unknown', () {
      expect(() => map({}), throwsFormatException);
      expect(() => map({'status': 'pending'}), throwsFormatException);
    });

    test('an approved payment has no transaction id', () {
      expect(
        () => map({'status': 'approved', 'authorizationCode': 'A1'}),
        throwsFormatException,
      );
    });

    test('a field has the wrong type', () {
      expect(
        () => map({
          'status': 'approved',
          'transactionId': 123,
          'authorizationCode': 'A1',
        }),
        throwsFormatException,
      );
    });
  });
}
