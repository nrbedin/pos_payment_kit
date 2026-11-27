import 'package:flutter_test/flutter_test.dart';
import 'package:pos_checkout_demo/app/core/data/terminal_datasource.dart';
import 'package:pos_checkout_demo/app/core/data/terminal_settings_storage.dart';
import 'package:pos_checkout_demo/app/core/domain/terminal_settings.dart';
import 'package:pos_checkout_demo/app/core/formatters/money.dart';
import 'package:pos_payment_kit/pos_payment_kit.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../fakes/fake_pos_platform.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('money', () {
    test('formatCents groups thousands', () {
      expect(formatCents(0), r'R$ 0,00');
      expect(formatCents(2590), r'R$ 25,90');
      expect(formatCents(123456789), r'R$ 1.234.567,89');
      expect(formatCentsForInput(123456), '1234,56');
    });

    test('parseAmountToCents accepts dot, comma and whole amounts', () {
      expect(parseAmountToCents('25.90'), 2590);
      expect(parseAmountToCents('1.234,56'), 123456);
      expect(parseAmountToCents('1234,56'), 123456);
      expect(parseAmountToCents('25,9'), 2590);
      expect(parseAmountToCents(' 25 '), 2500);
      expect(parseAmountToCents(r'R$ 0,05'), 5);
    });

    test('parseAmountToCents rejects anything else', () {
      expect(parseAmountToCents(''), isNull);
      expect(parseAmountToCents('abc'), isNull);
      expect(parseAmountToCents('25.999'), isNull);
      expect(parseAmountToCents('1.23,45'), isNull);
      expect(parseAmountToCents('25,999'), isNull);
      expect(parseAmountToCents('-5'), isNull);
      expect(parseAmountToCents('1,234.56'), isNull);
    });
  });

  group('TerminalDatasource', () {
    late FakePosPlatform platform;
    late TerminalDatasource terminal;

    setUp(() {
      platform = FakePosPlatform();
      terminal = TerminalDatasource(
          PosPaymentKit(platform: platform), TerminalSettingsStorage());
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
