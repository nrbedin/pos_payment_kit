import 'package:flutter_test/flutter_test.dart';
import 'package:pos_payment_kit/pos_payment_kit.dart';

void main() {
  test('fromCode finds every known code', () {
    for (final value in PosErrorCode.values) {
      expect(PosErrorCode.fromCode(value.code), value);
    }
  });

  test('fromCode returns unknown for a code it does not know', () {
    expect(PosErrorCode.fromCode('SOMETHING_NEW'), PosErrorCode.unknown);
    expect(PosErrorCode.fromCode(null), PosErrorCode.unknown);
  });

  test('codes are unique', () {
    final codes = PosErrorCode.values.map((value) => value.code).toSet();
    expect(codes, hasLength(PosErrorCode.values.length));
  });

  test('PosPaymentException.toString shows the code and the message', () {
    const error =
        PosPaymentException(PosErrorCode.gatewayBusy, message: 'Busy');

    expect(error.toString(), 'PosPaymentException(GATEWAY_BUSY: Busy)');
  });

  test('TerminalLanguage codes are BCP 47 tags', () {
    expect(TerminalLanguage.portugueseBrazil.code, 'pt-BR');
    expect(TerminalLanguage.english.code, 'en');
  });
}
