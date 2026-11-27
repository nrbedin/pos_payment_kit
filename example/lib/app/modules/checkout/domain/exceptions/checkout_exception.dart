/// Why a payment could not start or gave no result.
enum CheckoutFailure {
  /// Another payment or cancellation runs on the terminal.
  busy,

  /// The terminal is not started or did not start.
  notReady,

  /// The payment values are not valid. Trying again does not help.
  invalidPayment,

  /// Anything else.
  unexpected;

  /// Whether trying again can work.
  bool get canRetry => this != CheckoutFailure.invalidPayment;
}

/// A payment could not start or the terminal did not give a result.
///
/// A declined card is not an exception: it is a `RejectedPayment`.
class CheckoutException implements Exception {
  /// Creates the exception.
  const CheckoutException(this.failure, {this.detail});

  /// What went wrong.
  final CheckoutFailure failure;

  /// Technical detail for logs (not shown to the operator).
  final String? detail;

  @override
  String toString() =>
      'CheckoutException(${failure.name}${detail == null ? '' : ': $detail'})';
}
