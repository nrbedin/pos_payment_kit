import '../../../../core/domain/terminal_settings.dart';
import '../../domain/exceptions/settings_exception.dart';
import '../../domain/repositories/settings_repository.dart';
import '../mobx/settings_state.dart';
import '../mobx/settings_store.dart';

/// Rules of the settings screen.
class SettingsController {
  /// Creates the controller.
  SettingsController(this._repository, this.store);

  /// Payment timeouts the operator can pick.
  static const timeouts = [
    Duration(seconds: 10),
    Duration(seconds: 15),
    Duration(seconds: 30),
    Duration(seconds: 60),
  ];

  static final _terminalIdPattern = RegExp(r'^[A-Z0-9-]{3,20}$');

  final SettingsRepository _repository;

  /// Observable state of the screen.
  final SettingsStore store;

  /// Reads the settings in use and the terminal state.
  Future<void> load() async {
    store
      ..setLoad(const SettingsLoading())
      ..setApply(const ApplyIdle());
    store.setLoad(SettingsLoaded(await _repository.current()));
    await refreshStatus();
  }

  /// Reads the terminal state again.
  Future<void> refreshStatus() async {
    try {
      store.setStatus(await _repository.status());
    } on Exception {
      store.setStatus(null);
    }
  }

  /// Checks the form and switches the terminal to the new settings.
  ///
  /// [terminalIdText] is trimmed and upper-cased; it takes 3 to 20 letters,
  /// digits or dashes.
  Future<void> apply({
    required Gateway gateway,
    required String terminalIdText,
    required Duration paymentTimeout,
  }) async {
    if (store.isApplying) return;
    final terminalId = terminalIdText.trim().toUpperCase();
    if (!_terminalIdPattern.hasMatch(terminalId)) {
      store.setApply(const ApplyFailed(
          'The terminal id takes 3 to 20 letters, digits or dashes.'));
      return;
    }
    final target = TerminalSettings(
      gateway: gateway,
      terminalId: terminalId,
      paymentTimeout: paymentTimeout,
    );
    store.setApply(Applying(target));
    try {
      store
        ..setStatus(await _repository.apply(target))
        ..setLoad(SettingsLoaded(target))
        ..setApply(Applied(target));
    } on SettingsException catch (error) {
      store.setApply(ApplyFailed(error.message));
      await refreshStatus();
    }
  }
}
