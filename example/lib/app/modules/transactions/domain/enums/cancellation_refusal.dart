/// Why a cancellation did not go through. The UI texts come from the
/// localizations.
enum CancellationRefusal {
  /// The terminal does not know the transaction (another gateway, or an
  /// earlier session of the simulated terminal).
  notFound(canRetry: false),
  alreadyCancelled(canRetry: false),
  busy(),
  timedOut(),
  terminalError();

  const CancellationRefusal({this.canRetry = true});

  /// Whether trying again can work.
  final bool canRetry;
}
