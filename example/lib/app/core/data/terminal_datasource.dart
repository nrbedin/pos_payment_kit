import 'package:pos_payment_kit/pos_payment_kit.dart';

import '../domain/terminal_settings.dart';

/// Starts the terminal through the plugin, once, with the current
/// [TerminalSettings]. Shared by every module that talks to the terminal.
class TerminalDatasource {
  /// Creates the datasource.
  TerminalDatasource(this._kit);

  final PosPaymentKit _kit;
  final TerminalSettings _settings = TerminalSettings.defaults;
  Future<void>? _ready;

  /// Settings in use.
  TerminalSettings get settings => _settings;

  /// Starts the terminal if it is not running yet. Concurrent calls share
  /// the same start; a failed start is retried on the next call.
  ///
  /// Throws a [PosPaymentException] when the terminal cannot start.
  Future<void> ensureReady() {
    return _ready ??= _start(_settings).catchError((Object error) {
      _ready = null;
      throw error;
    });
  }

  Future<void> _start(TerminalSettings settings) => _kit.initialize(
        gateway: switch (settings.gateway) {
          Gateway.simPay => GatewayType.simPay,
          Gateway.novaPay => GatewayType.novaPay,
        },
        terminalId: settings.terminalId,
        paymentTimeout: settings.paymentTimeout,
      );
}
