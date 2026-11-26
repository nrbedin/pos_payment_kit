import 'package:pos_payment_kit/pos_payment_kit.dart';

import '../../../../core/data/models/terminal_settings_model.dart';
import '../../../../core/data/terminal_datasource.dart';
import '../models/terminal_status_model.dart';

/// Reads and switches the terminal settings through the plugin.
abstract interface class SettingsDatasource {
  /// Settings in use.
  Future<TerminalSettingsModel> current();

  /// Terminal state from the plugin.
  Future<TerminalStatusModel> status();

  /// Switches the terminal to [settings] and returns the new state.
  ///
  /// Throws a [PosPaymentException] when it cannot switch.
  Future<TerminalStatusModel> apply(TerminalSettingsModel settings);
}

/// [SettingsDatasource] on top of the shared [TerminalDatasource].
class PosSettingsDatasource implements SettingsDatasource {
  /// Creates the datasource.
  PosSettingsDatasource(this._terminal);

  final TerminalDatasource _terminal;

  @override
  Future<TerminalSettingsModel> current() async =>
      TerminalSettingsModel.fromEntity(await _terminal.loadSettings());

  @override
  Future<TerminalStatusModel> status() async =>
      TerminalStatusModel.fromPlugin(await _terminal.status());

  @override
  Future<TerminalStatusModel> apply(TerminalSettingsModel settings) async {
    final entity = settings.toEntity();
    if (entity == null) {
      throw const PosPaymentException(PosErrorCode.invalidArgument,
          message: 'Invalid settings');
    }
    await _terminal.apply(entity);
    return status();
  }
}
