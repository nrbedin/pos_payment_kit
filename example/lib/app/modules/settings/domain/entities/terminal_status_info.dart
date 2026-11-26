import '../../../../core/domain/terminal_settings.dart';

/// State of the terminal, as the settings screen shows it.
class TerminalStatusInfo {
  /// Creates the status.
  const TerminalStatusInfo({
    required this.initialized,
    required this.busy,
    this.gateway,
  });

  /// Whether a gateway is running.
  final bool initialized;

  /// Whether a payment or cancellation runs now.
  final bool busy;

  /// Gateway running. Null when not initialized.
  final Gateway? gateway;

  /// Short text for the UI.
  String get label {
    if (!initialized) return 'Not started (starts on the first payment)';
    final name = gateway?.label ?? 'Unknown gateway';
    return busy ? '$name · busy' : '$name · ready';
  }
}
