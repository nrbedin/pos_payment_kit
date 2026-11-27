import 'package:flutter_test/flutter_test.dart';
import 'package:pos_checkout_demo/app/core/data/app_language_storage.dart';
import 'package:pos_checkout_demo/app/core/data/terminal_datasource.dart';
import 'package:pos_checkout_demo/app/core/data/terminal_settings_storage.dart';
import 'package:pos_checkout_demo/app/core/domain/terminal_settings.dart';
import 'package:pos_checkout_demo/app/core/formatters/date_time.dart';
import 'package:pos_checkout_demo/app/core/formatters/money.dart';
import 'package:pos_payment_kit/pos_payment_kit.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../fakes/fake_pos_platform.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('money', () {
    test('formatCents uses the Brazilian separators by default', () {
      expect(formatCents(0), r'R$ 0,00');
      expect(formatCents(2590), r'R$ 25,90');
      expect(formatCents(123456789), r'R$ 1.234.567,89');
      expect(formatCentsForInput(123456), '1234,56');
    });

    test('formatCents in English keeps reais with English separators', () {
      expect(formatCents(123456789, decimalComma: false), r'R$ 1,234,567.89');
      expect(formatCentsForInput(123456, decimalComma: false), '1234.56');
    });

    test('formatDateTime in both formats', () {
      final time = DateTime(2026, 11, 26, 14, 5, 9);

      expect(formatDateTime(time), '26/11/2026 14:05:09');
      expect(formatDateTime(time, brazilian: false), '2026-11-26 14:05:09');
    });

    test('parseAmountToCents accepts both languages and whole amounts', () {
      expect(parseAmountToCents('25.90'), 2590);
      expect(parseAmountToCents('1.234,56'), 123456);
      expect(parseAmountToCents('1,234.56'), 123456);
      // Three digits after the sign are thousands, not cents.
      expect(parseAmountToCents('25.999'), 2599900);
      expect(parseAmountToCents('25,999'), 2599900);
      expect(parseAmountToCents('1234,56'), 123456);
      expect(parseAmountToCents('25,9'), 2590);
      expect(parseAmountToCents(' 25 '), 2500);
      expect(parseAmountToCents(r'R$ 0,05'), 5);
    });

    test('parseAmountToCents rejects anything else', () {
      expect(parseAmountToCents(''), isNull);
      expect(parseAmountToCents('abc'), isNull);
      expect(parseAmountToCents('1.23,45'), isNull);
      expect(parseAmountToCents('1.234.56'), isNull);
      expect(parseAmountToCents('25,9999'), isNull);
      expect(parseAmountToCents('-5'), isNull);
    });
  });

  group('TerminalDatasource', () {
    late FakePosPlatform platform;
    late TerminalDatasource terminal;

    setUp(() {
      platform = FakePosPlatform();
      terminal = TerminalDatasource(
        PosPaymentKit(platform: platform),
        TerminalSettingsStorage(),
        AppLanguageStorage(),
      );
    });

    tearDown(() => platform.close());

    test('starts the default gateway once', () async {
      await Future.wait([terminal.ensureReady(), terminal.ensureReady()]);
      await terminal.ensureReady();

      expect(platform.initializeCalls, hasLength(1));
      expect(platform.initializeCalls.single.gateway, GatewayType.novaPay);
      expect(platform.initializeCalls.single.terminalId,
          TerminalSettings.defaults.terminalId);
    });

    test('tries again after a failed start', () async {
      platform.initializeError =
          const PosPaymentException(PosErrorCode.terminalError);
      await expectLater(
          terminal.ensureReady(), throwsA(isA<PosPaymentException>()));

      platform.initializeError = null;
      await terminal.ensureReady();

      expect(platform.initializeCalls, hasLength(2));
    });
  });
}
