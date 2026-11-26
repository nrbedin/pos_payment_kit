import '../../domain/terminal_settings.dart';

/// [TerminalSettings] as saved in shared_preferences.
class TerminalSettingsModel {
  /// Creates the model.
  const TerminalSettingsModel({
    required this.gateway,
    required this.terminalId,
    required this.timeoutMs,
  });

  /// Model of [settings].
  factory TerminalSettingsModel.fromEntity(TerminalSettings settings) =>
      TerminalSettingsModel(
        gateway: settings.gateway.name,
        terminalId: settings.terminalId,
        timeoutMs: settings.paymentTimeout.inMilliseconds,
      );

  /// Reads a model saved with [toJson].
  factory TerminalSettingsModel.fromJson(Map<String, Object?> json) =>
      TerminalSettingsModel(
        gateway: json['gateway']! as String,
        terminalId: json['terminalId']! as String,
        timeoutMs: json['timeoutMs']! as int,
      );

  /// [Gateway] name.
  final String gateway;
  final String terminalId;
  final int timeoutMs;

  Map<String, Object?> toJson() => {
        'gateway': gateway,
        'terminalId': terminalId,
        'timeoutMs': timeoutMs,
      };

  /// Entity of this model, or null when the gateway is unknown.
  TerminalSettings? toEntity() {
    final type = Gateway.values.asNameMap()[gateway];
    if (type == null || terminalId.isEmpty || timeoutMs <= 0) return null;
    return TerminalSettings(
      gateway: type,
      terminalId: terminalId,
      paymentTimeout: Duration(milliseconds: timeoutMs),
    );
  }
}
