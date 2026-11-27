import '../../../core/domain/terminal_settings.dart';
import '../../../core/l10n/l10n.dart';
import '../domain/entities/terminal_status_info.dart';
import '../domain/exceptions/settings_exception.dart';

/// UI texts of the settings module, from its entities and enums.
extension SettingsTexts on AppLocalizations {
  String terminalStatus(TerminalStatusInfo? status) {
    if (status == null) return statusUnknown;
    if (!status.initialized) return statusNotStarted;
    final name = status.gateway?.label ?? statusUnknownGateway;
    return status.busy ? statusBusy(name) : statusReady(name);
  }

  String gatewayDescription(Gateway gateway) => switch (gateway) {
        Gateway.simPay => simPayDescription,
        Gateway.novaPay => novaPayDescription,
      };

  String settingsFailure(SettingsFailure failure) => switch (failure) {
        SettingsFailure.invalidTerminalId => settingsInvalidTerminalId,
        SettingsFailure.busy => settingsBusy,
        SettingsFailure.invalidSettings => settingsInvalid,
        SettingsFailure.startFailed => settingsStartFailed,
      };
}
