import 'package:flutter_test/flutter_test.dart';
import 'package:pos_checkout_demo/app/core/data/app_language_storage.dart';
import 'package:pos_checkout_demo/app/core/data/terminal_datasource.dart';
import 'package:pos_checkout_demo/app/core/data/terminal_settings_storage.dart';
import 'package:pos_checkout_demo/app/core/domain/app_language.dart';
import 'package:pos_checkout_demo/app/core/language/language_controller.dart';
import 'package:pos_checkout_demo/app/core/language/language_store.dart';
import 'package:pos_payment_kit/pos_payment_kit.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../fakes/fake_pos_platform.dart';

void main() {
  late FakePosPlatform platform;
  late PosPaymentKit kit;
  late TerminalDatasource terminal;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    platform = FakePosPlatform(stepDelay: const Duration(milliseconds: 10));
    kit = PosPaymentKit(platform: platform);
    terminal = TerminalDatasource(
      kit,
      TerminalSettingsStorage(),
      AppLanguageStorage(),
    );
  });

  tearDown(() => platform.close());

  group('AppLanguageStorage', () {
    test('Portuguese at first, then what was saved', () async {
      final storage = AppLanguageStorage();
      expect(await storage.read(), AppLanguage.portuguese);

      await storage.write(AppLanguage.english);

      expect(await storage.read(), AppLanguage.english);
    });

    test('an unknown saved value falls back to Portuguese', () async {
      SharedPreferences.setMockInitialValues(
          {AppLanguageStorage.storageKey: 'klingon'});

      expect(await AppLanguageStorage().read(), AppLanguage.portuguese);
    });
  });

  group('TerminalDatasource language', () {
    test('starts the terminal in the saved language', () async {
      await AppLanguageStorage().write(AppLanguage.english);

      await terminal.ensureReady();

      expect(
          platform.initializeCalls.single.language, TerminalLanguage.english);
    });

    test('before the first start, only keeps the language', () async {
      await terminal.setLanguage(AppLanguage.english);
      expect(platform.initializeCalls, isEmpty);

      await terminal.ensureReady();

      expect(
          platform.initializeCalls.single.language, TerminalLanguage.english);
    });

    test('a running terminal restarts in the new language', () async {
      await terminal.ensureReady();

      await terminal.setLanguage(AppLanguage.english);

      expect(platform.disposeCalls, 1);
      expect(platform.initializeCalls.map((c) => c.language), [
        TerminalLanguage.portugueseBrazil,
        TerminalLanguage.english,
      ]);
    });

    test('the same language does nothing', () async {
      await terminal.ensureReady();

      await terminal.setLanguage(AppLanguage.portuguese);

      expect(platform.disposeCalls, 0);
      expect(platform.initializeCalls, hasLength(1));
    });

    test('while busy, the next payment restarts it in the new language',
        () async {
      await terminal.ensureReady();
      final payment = kit.pay(PaymentRequest(
        amountInCents: 1000,
        method: PaymentMethod.debit,
        orderId: 'ORD-1',
      ));
      await pumpEventQueue();

      await terminal.setLanguage(AppLanguage.english);
      expect(platform.disposeCalls, 0);
      await payment;

      await terminal.ensureReady();
      expect(platform.initializeCalls.last.language, TerminalLanguage.english);
    });
  });

  group('LanguageController', () {
    test('loads, changes, saves and tells the terminal', () async {
      final store = LanguageStore();
      final controller =
          LanguageController(store, AppLanguageStorage(), terminal);
      await controller.load();
      expect(store.language, AppLanguage.portuguese);

      await controller.change(AppLanguage.english);

      expect(store.language, AppLanguage.english);
      expect(await AppLanguageStorage().read(), AppLanguage.english);
      await terminal.ensureReady();
      expect(
          platform.initializeCalls.single.language, TerminalLanguage.english);
    });
  });
}
