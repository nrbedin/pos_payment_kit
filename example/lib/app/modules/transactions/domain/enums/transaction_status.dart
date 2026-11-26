/// State of a transaction in the history.
enum TransactionStatus {
  approved('Approved'),
  cancelled('Cancelled');

  const TransactionStatus(this.label);

  /// Name shown in the UI.
  final String label;
}
