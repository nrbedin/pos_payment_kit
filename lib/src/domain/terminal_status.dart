import 'gateway_type.dart';

/// Current state of the native side.
class TerminalStatus {
  /// Creates a status.
  const TerminalStatus({
    required this.initialized,
    required this.busy,
    this.gateway,
  });

  /// Whether `initialize` ran and `dispose` did not run after it.
  final bool initialized;

  /// Gateway in use. Null when not initialized.
  final GatewayType? gateway;

  /// Whether a transaction is in progress.
  final bool busy;

  @override
  String toString() => 'TerminalStatus(initialized: $initialized, '
      'gateway: ${gateway?.name}, busy: $busy)';
}
