import 'pos_error_code.dart';

/// Thrown when a command fails before it gets a result: for example, when
/// the plugin is not initialized or the gateway is busy.
///
/// Payment outcomes such as a declined card are not exceptions. They come as
/// a `PaymentResult`.
class PosPaymentException implements Exception {
  /// Creates an exception with a normalized [code].
  const PosPaymentException(this.code, {this.message, this.rawCode});

  /// Normalized error code.
  final PosErrorCode code;

  /// Human-readable message from the native side, if any.
  final String? message;

  /// Code exactly as the native side sent it. Useful when [code] is
  /// [PosErrorCode.unknown].
  final String? rawCode;

  @override
  String toString() {
    final details = message == null ? '' : ': $message';
    return 'PosPaymentException(${code.code}$details)';
  }
}
