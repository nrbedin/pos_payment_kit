/// A payment could not start or the terminal did not give a result.
///
/// A declined card is not an exception: it is a `RejectedPayment`.
class CheckoutException implements Exception {
  /// Creates the exception.
  const CheckoutException(this.message, {this.canRetry = true});

  /// Message for the operator.
  final String message;

  /// Whether trying again can work.
  final bool canRetry;

  @override
  String toString() => 'CheckoutException($message)';
}
