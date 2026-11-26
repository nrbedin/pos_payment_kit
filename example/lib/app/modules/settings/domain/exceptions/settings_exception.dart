/// The terminal could not switch to the new settings.
class SettingsException implements Exception {
  /// Creates the exception.
  const SettingsException(this.message);

  /// Message for the operator.
  final String message;

  @override
  String toString() => 'SettingsException($message)';
}
