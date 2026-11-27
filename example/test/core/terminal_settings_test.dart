import 'package:flutter_test/flutter_test.dart';
import 'package:pos_checkout_demo/app/core/data/app_language_storage.dart';
import 'package:pos_checkout_demo/app/core/data/models/terminal_settings_model.dart';
import 'package:pos_checkout_demo/app/core/data/terminal_datasource.dart';
import 'package:pos_checkout_demo/app/core/data/terminal_settings_storage.dart';
import 'package:pos_checkout_demo/app/core/domain/terminal_settings.dart';
import 'package:pos_payment_kit/pos_payment_kit.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../fakes/fake_pos_platform.dart';

const _simPay = TerminalSettings(
  gateway: Gateway.simPay,
  terminalId: 'CAFE-02',
  paymentTimeout: Duration(seconds: 30),
);

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('TerminalSettingsModel', () {
    test('JSON round trip', () {
      final json = TerminalSettingsModel.fromEntity(_simPay).toJson();

      expect(json,
          {'gateway': 'simPay', 'terminalId': 'CAFE-02', 'timeoutMs': 30000});
      final back = TerminalSettingsModel.fromJson(json).toEntity()!;
      expect(back.gateway, Gateway.simPay);
      expect(back.paymentTimeout, const Duration(seconds: 30));
    });

    test('an unknown gateway gives no entity', () {
      expect(
        const TerminalSettingsModel(
                gateway: 'other', terminalId: 'T', timeoutMs: 1)
            .toEntity(),
        isNull,
      );
    });
  });

  group('TerminalSettingsStorage', () {
    test('reads what it wrote, and nothing at first', () async {
      final storage = TerminalSettingsStorage();
      expect(await storage.read(), isNull);

      await storage.write(_simPay);

      expect((await storage.read())!.terminalId, 'CAFE-02');
    });

    test('ignores data it cannot read', () async {
      SharedPreferences.setMockInitialValues(
          {TerminalSettingsStorage.storageKey: '{"gateway": 1}'});

      expect(await TerminalSettingsStorage().read(), isNull);
    });
  });

  group('TerminalDatasource', () {
    late FakePosPlatform platform;
    late TerminalDatasource terminal;

    setUp(() {
      platform = FakePosPlatform(stepDelay: const Duration(milliseconds: 10));
      terminal = TerminalDatasource(
        PosPaymentKit(platform: platform),
        TerminalSettingsStorage(),
        AppLanguageStorage(),
      );
    });

    tearDown(() => platform.close());

    test('starts with the saved settings', () async {
      await TerminalSettingsStorage().write(_simPay);

      await terminal.ensureReady();

      expect(platform.initializeCalls.single.gateway, GatewayType.simPay);
      expect(platform.initializeCalls.single.terminalId, 'CAFE-02');
      expect(terminal.settings.gateway, Gateway.simPay);
    });

    test('apply disposes, saves and initializes the new settings', () async {
      await terminal.ensureReady();

      await terminal.apply(_simPay);

      expect(platform.disposeCalls, 1);
      expect(platform.initializeCalls.map((c) => c.gateway),
          [GatewayType.novaPay, GatewayType.simPay]);
      expect((await TerminalSettingsStorage().read())!.gateway, Gateway.simPay);
      expect((await terminal.status()).gateway, GatewayType.simPay);

      // Later payments do not start the terminal again.
      await terminal.ensureReady();
      expect(platform.initializeCalls, hasLength(2));
    });

    test('apply is refused while a payment runs', () async {
      await terminal.ensureReady();
      final payment = PosPaymentKit(platform: platform).pay(PaymentRequest(
        amountInCents: 1000,
        method: PaymentMethod.debit,
        orderId: 'ORD-1',
      ));
      await pumpEventQueue();

      await expectLater(
        terminal.apply(_simPay),
        throwsA(isA<PosPaymentException>()
            .having((e) => e.code, 'code', PosErrorCode.gatewayBusy)),
      );
      expect(platform.disposeCalls, 0);
      await payment;
    });

    test('a failed start keeps the new settings for the next try', () async {
      platform.initializeError =
          const PosPaymentException(PosErrorCode.terminalError);

      await expectLater(
          terminal.apply(_simPay), throwsA(isA<PosPaymentException>()));
      expect(terminal.settings.terminalId, 'CAFE-02');

      platform.initializeError = null;
      await terminal.ensureReady();
      expect(platform.initializeCalls.last.terminalId, 'CAFE-02');
    });
  });
}
