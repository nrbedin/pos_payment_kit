import '../../../../core/domain/terminal_settings.dart';
import '../entities/terminal_status_info.dart';

/// What the settings module needs.
abstract interface class SettingsRepository {
  /// Settings in use.
  Future<TerminalSettings> current();

  /// Current state of the terminal.
  Future<TerminalStatusInfo> status();

  /// Stops the gateway in use, saves [settings], starts the new gateway and
  /// returns the new state.
  ///
  /// Throws a `SettingsException` when the terminal is busy or the new
  /// gateway cannot start.
  Future<TerminalStatusInfo> apply(TerminalSettings settings);
}
