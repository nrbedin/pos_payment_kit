import 'package:flutter_test/flutter_test.dart';
import 'package:pos_checkout_demo/app/core/data/app_language_storage.dart';
import 'package:pos_checkout_demo/app/core/data/models/terminal_settings_model.dart';
import 'package:pos_checkout_demo/app/core/data/terminal_datasource.dart';
import 'package:pos_checkout_demo/app/core/data/terminal_settings_storage.dart';
import 'package:pos_checkout_demo/app/core/domain/terminal_settings.dart';
import 'package:pos_checkout_demo/app/modules/settings/data/datasources/settings_datasource.dart';
import 'package:pos_checkout_demo/app/modules/settings/data/models/terminal_status_model.dart';
import 'package:pos_checkout_demo/app/modules/settings/data/repositories/settings_repository_impl.dart';
import 'package:pos_checkout_demo/app/modules/settings/domain/exceptions/settings_exception.dart';
import 'package:pos_payment_kit/pos_payment_kit.dart' as pos;
import 'package:shared_preferences/shared_preferences.dart';

import '../../../fakes/fake_pos_platform.dart';

const _simPay = TerminalSettings(gateway: Gateway.simPay, terminalId: 'T-02');

/// Datasource that throws on apply when [error] is set.
class _FakeDatasource implements SettingsDatasource {
  Object? error;

  @override
  Future<TerminalSettingsModel> current() async =>
      TerminalSettingsModel.fromEntity(TerminalSettings.defaults);

  @override
  Future<TerminalStatusModel> status() async =>
      const TerminalStatusModel(initialized: false, busy: false);

  @override
  Future<TerminalStatusModel> apply(TerminalSettingsModel settings) async {
    final pending = error;
    if (pending != null) throw pending;
    return TerminalStatusModel(
        initialized: true, busy: false, gateway: settings.gateway);
  }
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('TerminalStatusModel reads the plugin status and JSON', () {
    final model = TerminalStatusModel.fromPlugin(const pos.TerminalStatus(
        initialized: true, busy: true, gateway: pos.GatewayType.simPay));

    final entity = TerminalStatusModel.fromJson(model.toJson()).toEntity();

    expect(entity.initialized, isTrue);
    expect(entity.busy, isTrue);
    expect(entity.gateway, Gateway.simPay);
    expect(
      const TerminalStatusModel(initialized: false, busy: false)
          .toEntity()
          .gateway,
      isNull,
    );
  });

  test('PosSettingsDatasource switches the shared terminal', () async {
    final platform = FakePosPlatform();
    addTearDown(platform.close);
    final datasource = PosSettingsDatasource(TerminalDatasource(
      pos.PosPaymentKit(platform: platform),
      TerminalSettingsStorage(),
      AppLanguageStorage(),
    ));

    expect((await datasource.current()).gateway, 'novaPay');
    expect((await datasource.status()).initialized, isFalse);

    final status =
        await datasource.apply(TerminalSettingsModel.fromEntity(_simPay));

    expect(status.initialized, isTrue);
    expect(status.gateway, 'simPay');
    expect(platform.initializeCalls.single.terminalId, 'T-02');
    expect((await datasource.current()).terminalId, 'T-02');
  });

  group('SettingsRepositoryImpl', () {
    late _FakeDatasource datasource;
    late SettingsRepositoryImpl repository;

    setUp(() {
      datasource = _FakeDatasource();
      repository = SettingsRepositoryImpl(datasource);
    });

    test('returns the current settings and the new status', () async {
      expect((await repository.current()).gateway, Gateway.novaPay);

      final status = await repository.apply(_simPay);

      expect(status.initialized, isTrue);
      expect(status.gateway, Gateway.simPay);
    });

    test('turns plugin errors into SettingsException', () async {
      Future<SettingsException> errorFor(pos.PosErrorCode code) async {
        datasource.error = pos.PosPaymentException(code);
        try {
          await repository.apply(_simPay);
        } on SettingsException catch (e) {
          return e;
        }
        throw StateError('no exception');
      }

      expect((await errorFor(pos.PosErrorCode.gatewayBusy)).failure,
          SettingsFailure.busy);
      expect((await errorFor(pos.PosErrorCode.invalidArgument)).failure,
          SettingsFailure.invalidSettings);
      final start = await errorFor(pos.PosErrorCode.terminalError);
      expect(start.failure, SettingsFailure.startFailed);
      expect(start.detail, contains('TERMINAL_ERROR'));
    });
  });
}
