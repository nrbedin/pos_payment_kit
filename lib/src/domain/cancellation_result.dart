import 'pos_error_code.dart';

/// Outcome of cancelling (voiding) an approved payment.
sealed class CancellationResult {
  const CancellationResult();
}

/// The payment was cancelled.
final class CancellationSucceeded extends CancellationResult {
  /// Creates a successful cancellation.
  const CancellationSucceeded({this.message});

  /// Message to show to the operator, if any.
  final String? message;

  @override
  String toString() => 'CancellationSucceeded(message: $message)';
}

/// The gateway refused the cancellation, for example because the
/// transaction was already cancelled.
final class CancellationRejected extends CancellationResult {
  /// Creates a rejected cancellation.
  const CancellationRejected({required this.errorCode, this.message});

  /// Why the cancellation was refused.
  final PosErrorCode errorCode;

  /// Message to show to the operator, if any.
  final String? message;

  @override
  String toString() =>
      'CancellationRejected(errorCode: ${errorCode.code}, message: $message)';
}
