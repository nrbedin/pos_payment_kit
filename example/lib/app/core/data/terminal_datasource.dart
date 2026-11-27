import 'package:pos_payment_kit/pos_payment_kit.dart';

import '../domain/app_language.dart';
import '../domain/terminal_settings.dart';
import 'app_language_storage.dart';
import 'terminal_settings_storage.dart';

/// Owns the terminal: starts it through the plugin, once, with the saved
/// [TerminalSettings] and [AppLanguage], and restarts it when they change.
/// Shared by every module that talks to the terminal.
class TerminalDatasource {
  /// Creates the datasource.
  TerminalDatasource(this._kit, this._storage, this._languageStorage);

  final PosPaymentKit _kit;
  final TerminalSettingsStorage _storage;
  final AppLanguageStorage _languageStorage;
  TerminalSettings? _settings;
  AppLanguage? _language;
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
  Future<void> apply(TerminalSettings next) => _restart(() async {
        _settings = next;
        await _storage.write(next);
      });

  /// Makes the terminal show its texts in [language].
  ///
  /// The plugin takes the language in `initialize`, so a running terminal is
  /// restarted (`dispose` + `initialize`). A terminal that is not running
  /// yet only keeps it for its first start. If the restart cannot happen
  /// now (for example, the terminal is busy), the next payment starts the
  /// terminal again with [language].
  Future<void> setLanguage(AppLanguage language) async {
    if (language == await _loadLanguage()) return;
    final running = _ready != null;
    _language = language;
    if (!running) return;
    try {
      await _restart(() async {});
    } on PosPaymentException {
      _ready = null;
    }
  }

  Future<void> _restart(Future<void> Function() change) async {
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
    await change();
    await ensureReady();
  }

  Future<AppLanguage> _loadLanguage() async =>
      _language ??= await _languageStorage.read();

  Future<void> _start() async {
    final settings = await loadSettings();
    final language = await _loadLanguage();
    await _kit.initialize(
      gateway: switch (settings.gateway) {
        Gateway.simPay => GatewayType.simPay,
        Gateway.novaPay => GatewayType.novaPay,
      },
      terminalId: settings.terminalId,
      paymentTimeout: settings.paymentTimeout,
      language: switch (language) {
        AppLanguage.portuguese => TerminalLanguage.portugueseBrazil,
        AppLanguage.english => TerminalLanguage.english,
      },
    );
  }
}
