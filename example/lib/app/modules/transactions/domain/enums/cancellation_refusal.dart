/// Why a cancellation did not go through.
enum CancellationRefusal {
  notFound(
    'The terminal does not know this transaction. It may be from another '
    'gateway or from an earlier session of the simulated terminal.',
    canRetry: false,
  ),
  alreadyCancelled('This transaction was already cancelled.', canRetry: false),
  busy('The terminal is busy with another operation. Wait a moment.'),
  timedOut('The terminal did not answer. Try again.'),
  terminalError('The terminal could not cancel the transaction.');

  const CancellationRefusal(this.message, {this.canRetry = true});

  /// Explanation for the operator.
  final String message;

  /// Whether trying again can work.
  final bool canRetry;
}
