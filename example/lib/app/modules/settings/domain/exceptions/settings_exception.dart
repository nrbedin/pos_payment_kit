/// Why the terminal settings were not applied. The UI texts come from the
/// localizations.
enum SettingsFailure {
  /// The terminal id has the wrong format. Checked before any terminal call.
  invalidTerminalId,

  /// A payment or cancellation runs on the terminal.
  busy,

  /// The plugin refused the values.
  invalidSettings,

  /// The new gateway did not start.
  startFailed,
}

/// The terminal could not switch to the new settings.
class SettingsException implements Exception {
  /// Creates the exception.
  const SettingsException(this.failure, {this.detail});

  /// What went wrong.
  final SettingsFailure failure;

  /// Technical detail for logs (not shown to the operator).
  final String? detail;

  @override
  String toString() =>
      'SettingsException(${failure.name}${detail == null ? '' : ': $detail'})';
}
