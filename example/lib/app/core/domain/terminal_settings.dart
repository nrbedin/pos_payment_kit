/// Gateways the app can use. The data layer maps them to the plugin.
enum Gateway {
  simPay('SimPay'),
  novaPay('NovaPay');

  const Gateway(this.label);

  /// Name shown in the UI.
  final String label;
}

/// Which gateway and terminal the app uses.
class TerminalSettings {
  /// Creates the settings.
  const TerminalSettings({
    required this.gateway,
    required this.terminalId,
    this.paymentTimeout = const Duration(seconds: 15),
  });

  /// Settings used when the app starts.
  static const defaults = TerminalSettings(
    gateway: Gateway.novaPay,
    terminalId: 'AURORA-01',
  );

  /// Gateway in use.
  final Gateway gateway;

  /// Id of the terminal.
  final String terminalId;

  /// How long a payment can take before it times out.
  final Duration paymentTimeout;
}
