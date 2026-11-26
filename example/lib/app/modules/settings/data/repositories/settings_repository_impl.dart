import 'package:pos_payment_kit/pos_payment_kit.dart';

import '../../../../core/data/models/terminal_settings_model.dart';
import '../../../../core/domain/terminal_settings.dart';
import '../../domain/entities/terminal_status_info.dart';
import '../../domain/exceptions/settings_exception.dart';
import '../../domain/repositories/settings_repository.dart';
import '../datasources/settings_datasource.dart';

/// [SettingsRepository] on top of the [SettingsDatasource]. Turns plugin
/// errors into [SettingsException]s.
class SettingsRepositoryImpl implements SettingsRepository {
  /// Creates the repository.
  SettingsRepositoryImpl(this._datasource);

  final SettingsDatasource _datasource;

  @override
  Future<TerminalSettings> current() async =>
      (await _datasource.current()).toEntity() ?? TerminalSettings.defaults;

  @override
  Future<TerminalStatusInfo> status() async =>
      (await _datasource.status()).toEntity();

  @override
  Future<TerminalStatusInfo> apply(TerminalSettings settings) async {
    try {
      final status =
          await _datasource.apply(TerminalSettingsModel.fromEntity(settings));
      return status.toEntity();
    } on PosPaymentException catch (error) {
      throw SettingsException(switch (error.code) {
        PosErrorCode.gatewayBusy =>
          'The terminal is busy. Wait for the payment or cancellation to '
              'finish.',
        PosErrorCode.invalidArgument => 'Check the settings and try again.',
        _ => 'The terminal did not start with these settings '
            '(${error.code.code}). The next payment tries again.',
      });
    }
  }
}
