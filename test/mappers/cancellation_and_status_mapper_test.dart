import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos_payment_kit/pos_payment_kit.dart';
import 'package:pos_payment_kit/src/mappers/cancellation_result_mapper.dart';
import 'package:pos_payment_kit/src/mappers/pos_payment_exception_mapper.dart';
import 'package:pos_payment_kit/src/mappers/terminal_status_mapper.dart';

void main() {
  group('CancellationResultMapper', () {
    test('reads a successful cancellation', () {
      expect(
        CancellationResultMapper.fromMap(
            {'status': 'cancelled', 'message': 'Cancelled'}),
        isA<CancellationSucceeded>()
            .having((r) => r.message, 'message', 'Cancelled'),
      );
    });

    test('reads a rejected cancellation with its error code', () {
      expect(
        CancellationResultMapper.fromMap(
            {'status': 'rejected', 'errorCode': 'ALREADY_CANCELLED'}),
        isA<CancellationRejected>().having(
            (r) => r.errorCode, 'errorCode', PosErrorCode.alreadyCancelled),
      );
    });

    test('throws FormatException for an unknown status', () {
      expect(
        () => CancellationResultMapper.fromMap({'status': 'maybe'}),
        throwsFormatException,
      );
    });
  });

  group('TerminalStatusMapper', () {
    test('reads an initialized status', () {
      expect(
        TerminalStatusMapper.fromMap(
            {'initialized': true, 'gateway': 'novaPay', 'busy': true}),
        isA<TerminalStatus>()
            .having((s) => s.initialized, 'initialized', true)
            .having((s) => s.gateway, 'gateway', GatewayType.novaPay)
            .having((s) => s.busy, 'busy', true),
      );
    });

    test('reads a status without gateway', () {
      expect(
        TerminalStatusMapper.fromMap({'initialized': false, 'busy': false})
            .gateway,
        isNull,
      );
    });

    test('throws FormatException for an unknown gateway', () {
      expect(
        () => TerminalStatusMapper.fromMap(
            {'initialized': true, 'gateway': 'other', 'busy': false}),
        throwsFormatException,
      );
    });
  });

  group('PosPaymentExceptionMapper', () {
    test('maps the native code and keeps the raw code', () {
      final error = PosPaymentExceptionMapper.fromPlatformException(
        PlatformException(code: 'GATEWAY_BUSY', message: 'Busy'),
      );

      expect(error.code, PosErrorCode.gatewayBusy);
      expect(error.message, 'Busy');
      expect(error.rawCode, 'GATEWAY_BUSY');
    });

    test('maps a format error to INVALID_RESPONSE', () {
      final error = PosPaymentExceptionMapper.fromFormatException(
        const FormatException('bad map'),
      );

      expect(error.code, PosErrorCode.invalidResponse);
      expect(error.message, 'bad map');
    });
  });
}
