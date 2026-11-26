import 'package:pos_payment_kit/pos_payment_kit.dart';

import '../domain/terminal_settings.dart';
import 'terminal_settings_storage.dart';

/// Owns the terminal: starts it through the plugin, once, with the saved
/// [TerminalSettings], and switches it to new settings. Shared by every
/// module that talks to the terminal.
class TerminalDatasource {
  /// Creates the datasource.
  TerminalDatasource(this._kit, this._storage);

  final PosPaymentKit _kit;
  final TerminalSettingsStorage _storage;
  TerminalSettings? _settings;
  Future<void>? _ready;

  /// Settings in use. Before [loadSettings] or [ensureReady], the defaults.
  TerminalSettings get settings => _settings ?? TerminalSettings.defaults;

  /// Reads the saved settings (once), or the defaults when there are none.
  Future<TerminalSettings> loadSettings() async =>
      _settings ??= await _storage.read() ?? TerminalSettings.defaults;

  /// Starts the terminal if it is not running yet. Concurrent calls share
  /// the same start; a failed start is retried on the next call.
  ///
  /// Throws a [PosPaymentException] when the terminal cannot start.
  Future<void> ensureReady() {
    return _ready ??= _start().catchError((Object error) {
      _ready = null;
      throw error;
    });
  }

  /// Current state of the terminal, from the plugin.
  Future<TerminalStatus> status() => _kit.getStatus();

  /// Switches to [next]: stops the gateway in use (`dispose`), saves [next]
  /// and starts it (`initialize`).
  ///
  /// Throws a [PosPaymentException] with `GATEWAY_BUSY` while a payment or
  /// cancellation runs (disposing would stop it), or when [next] cannot
  /// start. [next] stays saved, so the next payment tries it again.
  Future<void> apply(TerminalSettings next) async {
    if ((await _kit.getStatus()).busy) {
      throw const PosPaymentException(
        PosErrorCode.gatewayBusy,
        message: 'Wait for the operation in progress to finish.',
      );
    }
    final pending = _ready;
    if (pending != null) {
      try {
        await pending;
      } on Object {
        // A failed start of the old settings does not matter any more.
      }
    }
    await _kit.dispose();
    _ready = null;
    _settings = next;
    await _storage.write(next);
    await ensureReady();
  }

  Future<void> _start() async {
    final settings = await loadSettings();
    await _kit.initialize(
      gateway: switch (settings.gateway) {
        Gateway.simPay => GatewayType.simPay,
        Gateway.novaPay => GatewayType.novaPay,
      },
      terminalId: settings.terminalId,
      paymentTimeout: settings.paymentTimeout,
    );
  }
}
