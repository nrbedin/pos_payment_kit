import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:pos_checkout_demo/app/core/domain/terminal_settings.dart';
import 'package:pos_checkout_demo/app/modules/settings/domain/entities/terminal_status_info.dart';
import 'package:pos_checkout_demo/app/modules/settings/domain/exceptions/settings_exception.dart';
import 'package:pos_checkout_demo/app/modules/settings/domain/repositories/settings_repository.dart';
import 'package:pos_checkout_demo/app/modules/settings/presentation/controller/settings_controller.dart';
import 'package:pos_checkout_demo/app/modules/settings/presentation/mobx/settings_state.dart';
import 'package:pos_checkout_demo/app/modules/settings/presentation/mobx/settings_store.dart';

/// Repository where an apply waits for the test to complete
/// [pendingApply], so the test sees the "applying" state.
class _FakeRepository implements SettingsRepository {
  TerminalSettings settings = TerminalSettings.defaults;
  TerminalStatusInfo statusInfo =
      const TerminalStatusInfo(initialized: false, busy: false);
  Completer<TerminalStatusInfo>? pendingApply;
  final applied = <TerminalSettings>[];

  @override
  Future<TerminalSettings> current() async => settings;

  @override
  Future<TerminalStatusInfo> status() async => statusInfo;

  @override
  Future<TerminalStatusInfo> apply(TerminalSettings next) {
    applied.add(next);
    return (pendingApply = Completer()).future;
  }
}

void main() {
  late _FakeRepository repository;
  late SettingsStore store;
  late SettingsController controller;

  setUp(() async {
    repository = _FakeRepository();
    store = SettingsStore();
    controller = SettingsController(repository, store);
    await controller.load();
  });

  Future<void> apply({String terminalId = 'cafe-02'}) => controller.apply(
        gateway: Gateway.simPay,
        terminalIdText: terminalId,
        paymentTimeout: const Duration(seconds: 30),
      );

  test('load shows the settings in use and the terminal state', () {
    expect((store.load as SettingsLoaded).settings.gateway, Gateway.novaPay);
    expect(store.status!.initialized, isFalse);
    expect(store.apply, isA<ApplyIdle>());
  });

  test('applying, then applied with the new settings and status', () async {
    final future = apply();
    expect(store.apply, isA<Applying>());
    expect(store.isApplying, isTrue);

    repository.pendingApply!.complete(const TerminalStatusInfo(
        initialized: true, busy: false, gateway: Gateway.simPay));
    await future;

    final applied = store.apply as Applied;
    expect(applied.settings.terminalId, 'CAFE-02'); // Upper-cased.
    expect((store.load as SettingsLoaded).settings.gateway, Gateway.simPay);
    expect(store.status!.gateway, Gateway.simPay);
    expect(store.isApplying, isFalse);
  });

  test('an invalid terminal id is refused without touching the terminal',
      () async {
    await apply(terminalId: 'x');
    expect((store.apply as ApplyFailed).failure,
        SettingsFailure.invalidTerminalId);

    await apply(terminalId: 'has space');
    expect(store.apply, isA<ApplyFailed>());
    expect(repository.applied, isEmpty);
  });

  test('a second apply while applying is ignored', () async {
    final first = apply();
    await apply();

    expect(repository.applied, hasLength(1));
    repository.pendingApply!
        .complete(const TerminalStatusInfo(initialized: true, busy: false));
    await first;
  });

  test('a failure shows its reason and reads the state again', () async {
    final future = apply();
    repository.statusInfo = const TerminalStatusInfo(
        initialized: true, busy: true, gateway: Gateway.novaPay);
    repository.pendingApply!
        .completeError(const SettingsException(SettingsFailure.busy));
    await future;

    expect((store.apply as ApplyFailed).failure, SettingsFailure.busy);
    expect(store.status!.busy, isTrue);
    expect((store.load as SettingsLoaded).settings.gateway, Gateway.novaPay);
  });
}
